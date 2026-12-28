//! Additional camera-facing layers for named spell emitters only.
//! The original texture cache, actor state and gameplay RNG stay untouched.
use crate::{CreatedDevice, RenderLoop, TrianglesDrawRequest, draw::GouraudVertexInput, texture};
use std::{cell::Cell, io::Cursor, sync::LazyLock};

static ENABLED: LazyLock<bool> =
    LazyLock::new(|| std::env::var("HP2_SPELL_FX").as_deref() == Ok("1"));
static TRACE: LazyLock<bool> =
    LazyLock::new(|| std::env::var("HP2_FX_TRACE").as_deref() == Ok("1"));

#[derive(Clone, Copy, Debug, PartialEq)]
enum Sprite {
    Wand,
    Orb,
    Impact,
}

fn classify(class: &str) -> Option<Sprite> {
    let name = class.strip_prefix("HPParticle.")?.to_ascii_lowercase();
    match name.as_str() {
        "lumoslightfx" | "allspellcast_fx" | "spellfirefx" | "flip_wand" | "incend_wand"
        | "repairo_wand" | "levitate_wand" | "petri_wand" | "avifors_wand" => Some(Sprite::Wand),
        "skurge_fly"
        | "wing_fly"
        | "rictusempra_fly"
        | "incend_fly"
        | "repairo_fly"
        | "levitate_fly"
        | "petri_fly"
        | "verd_fly"
        | "spongify_fly"
        | "aloh_fly"
        | "avifors_fly"
        | "duelmimblewimble_fly"
        | "duelrictusempra_fly"
        | "flip_fly"
        | "lumos_fly"
        | "diffindo_fly"
        | "duelexpelliarmus_fly"
        | "spellvoldtrackingfx"
        | "spellvoldstraightfx" => Some(Sprite::Orb),
        "flip_hit"
        | "aloh_hit"
        | "lumos_hit"
        | "rictusempra_hit"
        | "incend_hit"
        | "repairo_hit"
        | "levitate_hit"
        | "petri_hit"
        | "wing_hit"
        | "verd_hit"
        | "spongify_hit"
        | "skurgespell_hit"
        | "skurge_hit2"
        | "skurge_hit"
        | "avifors_hit"
        | "diffindo_hit"
        | "duelexpelliarmus_hit"
        | "duelmimblewimble_hit"
        | "duelrictusempra_hit" => Some(Sprite::Impact),
        _ => None,
    }
}

pub fn enabled() -> bool {
    *ENABLED
}

thread_local! {
    static ACTIVE: Cell<Option<(Sprite,f32)>> = const { Cell::new(None) };
}
#[must_use]
pub struct Scope(Option<(Sprite, f32)>);
impl Drop for Scope {
    fn drop(&mut self) {
        ACTIVE.set(self.0);
    }
}
pub fn enter(class: &str, seconds: f32) -> Scope {
    let effect = classify(class)
        .filter(|_| seconds.is_finite())
        .map(|s| (s, seconds));
    Scope(ACTIVE.replace(effect))
}

// Decode once per model, convert straight alpha to additive emission and
// feather the outer radius. A square central crop keeps circular waves round.
fn decode(bytes: &[u8]) -> Option<Vec<u8>> {
    let mut reader = png::Decoder::new(Cursor::new(bytes)).read_info().ok()?;
    let mut pixels = vec![0; reader.output_buffer_size()?];
    let info = reader.next_frame(&mut pixels).ok()?;
    if info.color_type != png::ColorType::Rgba || info.bit_depth != png::BitDepth::Eight {
        return None;
    }
    let (w, h) = (info.width as usize, info.height as usize);
    let edge = w.min(h);
    let mut result = Vec::with_capacity(SIDE * SIDE * 4);
    for y in 0..SIDE {
        for x in 0..SIDE {
            let mut energy = 0.0;
            for j in 0..2 {
                for i in 0..2 {
                    let sx = (w - edge) / 2 + (4 * x + 2 * i + 1) * edge / (4 * SIDE);
                    let sy = (h - edge) / 2 + (4 * y + 2 * j + 1) * edge / (4 * SIDE);
                    let p = &pixels[4 * (sy * w + sx)..];
                    let lum = (f32::from(p[0]) + 2.0 * f32::from(p[1]) + f32::from(p[2])) / 1020.0;
                    let alpha = f32::from(p[3]) / 255.0;
                    energy += 0.25 * lum.powi(3) * alpha * alpha;
                }
            }
            let r =
                ((x as f32 + 0.5) / SIDE as f32 - 0.5).hypot((y as f32 + 0.5) / SIDE as f32 - 0.5);
            let light = (255.0 * energy.powi(2) * ((0.5 - r) * 14.0).clamp(0.0, 1.0)) as u8;
            result.extend_from_slice(&[light, light, light, 255]);
        }
    }
    Some(result)
}
const SIDE: usize = 384;
fn model(sprite: Sprite) -> Option<&'static [u8]> {
    static WAND: LazyLock<Option<Vec<u8>>> = LazyLock::new(|| decode(include_bytes!("wand.png")));
    static ORB: LazyLock<Option<Vec<u8>>> = LazyLock::new(|| decode(include_bytes!("orb.png")));
    static HIT: LazyLock<Option<Vec<u8>>> = LazyLock::new(|| decode(include_bytes!("impact.png")));
    match sprite {
        Sprite::Wand => WAND.as_deref(),
        Sprite::Orb => ORB.as_deref(),
        Sprite::Impact => HIT.as_deref(),
    }
}

impl RenderLoop {
    pub fn queue_actor_triangles(
        &mut self,
        gpu: &CreatedDevice,
        req: TrianglesDrawRequest,
        v: &[GouraudVertexInput],
    ) {
        let effect = ACTIVE
            .get()
            .filter(|_| req.poly_flags & 4 != 0 && !v.is_empty());
        let Some((sprite, t)) = effect else {
            self.queue_triangles(req, v);
            return;
        };
        let Some(cached) = self.texture_cache.get(req.cache_id) else {
            return;
        };
        let (u, vv) =
            texture::texture_uv_mult(req.u_scale, req.v_scale, cached.width, cached.height);
        // Preserve the authored colour, lifetime, occlusion and spawn timing.
        // Only complete billboards get new geometry. Near-plane clips and
        // stretched primitives keep their original silhouette.
        if !v.len().is_multiple_of(6) || !u.is_finite() || !vv.is_finite() {
            self.queue_triangles(req, v);
            return;
        }
        let mut base = req;
        let flags = base.poly_flags;
        let alpha = base.texture_alpha;
        let mut layer = Vec::with_capacity(v.len());
        let mut motes = Vec::with_capacity(30);
        let mut arc = Vec::with_capacity(6);
        let mut wave = Vec::new();
        let mut largest = 0.0;
        for quad in v.chunks_exact(6) {
            let mut lo = [f32::INFINITY; 2];
            let mut hi = [f32::NEG_INFINITY; 2];
            let mut corners = 0u8;
            for point in quad {
                for i in 0..2 {
                    lo[i] = lo[i].min(point.coords[i]);
                    hi[i] = hi[i].max(point.coords[i]);
                }
                let a = point.tex_coords[0] * u;
                let b = point.tex_coords[1] * vv;
                if (a - a.round()).abs() < 0.07
                    && (b - b.round()).abs() < 0.07
                    && (-0.01..=1.01).contains(&a)
                    && (-0.01..=1.01).contains(&b)
                {
                    corners |= 1 << ((a > 0.5) as u8 + 2 * (b > 0.5) as u8);
                }
            }
            let width = hi[0] - lo[0];
            let height = hi[1] - lo[1];
            if corners != 15 || width <= 0.0 || !(0.65..1.55).contains(&(height / width)) {
                continue;
            }
            let center = [(lo[0] + hi[0]) * 0.5, (lo[1] + hi[1]) * 0.5];
            let (size, angle, gain) = match sprite {
                Sprite::Wand => (
                    1.42 + 0.12 * (5.2 * t).sin(),
                    0.55 * t + 0.22 * (3.0 * t).sin(),
                    0.77,
                ),
                Sprite::Orb => (1.45 + 0.10 * (8.0 * t).sin(), -3.7 * t, 0.86),
                Sprite::Impact => (1.78, 0.83 * t, 1.0),
            };
            let add = |output: &mut Vec<GouraudVertexInput>,
                       scale: f32,
                       theta: f32,
                       x: f32,
                       y: f32,
                       gain: f32| {
                let (sin, cos) = theta.sin_cos();
                for src in quad {
                    let mut point = *src;
                    let dx = (src.coords[0] - center[0]) * scale;
                    let dy = (src.coords[1] - center[1]) * scale;
                    point.coords[0] = center[0] + x + dx * cos - dy * sin;
                    point.coords[1] = center[1] + y + dx * sin + dy * cos;
                    point.tex_coords = [
                        (src.tex_coords[0] * u).round(),
                        (src.tex_coords[1] * vv).round(),
                    ];
                    let rgb = &mut point.light_color[..3];
                    let peak = rgb[0].max(rgb[1]).max(rgb[2]);
                    for channel in rgb {
                        *channel = (0.70 * *channel + 0.30 * peak) * gain;
                    }
                    output.push(point);
                }
            };
            add(&mut layer, size, angle, 0.0, 0.0, gain);
            // One gently precessing arc and five independently phased embers
            // per wand emitter. Never duplicate them across a particle cloud.
            if sprite == Sprite::Orb && width > largest {
                largest = width;
                wave.clear();
                // A soft expanding ring follows the most visible mote.
                let phase = (t * 1.25).fract();
                let lift = (phase * std::f32::consts::PI).sin();
                add(
                    &mut wave,
                    1.0 + 1.55 * phase,
                    -0.8 * t,
                    0.0,
                    0.0,
                    lift * 0.85,
                );
            }
            if sprite == Sprite::Wand && width > largest {
                largest = width;
                arc.clear();
                motes.clear();
                add(&mut arc, 1.26, -t * 1.8, 0.0, 0.0, 0.65);
                for i in 0..5 {
                    let phase = i as f32 * 2.39996;
                    let a = phase + t * (1.8 + i as f32 * 0.22);
                    let r = width * (0.56 + 0.16 * (phase + 2.1 * t).sin());
                    let pulse = 0.5 + 0.5 * (3.5 * t + phase).cos();
                    add(
                        &mut motes,
                        0.16 + 0.18 * pulse,
                        a * 0.5,
                        a.cos() * r,
                        a.sin() * r * 0.72,
                        0.52 + pulse * 0.83,
                    );
                }
            }
        }
        if layer.len() == v.len() {
            base.diffuse = Some(base.diffuse.unwrap_or(1.0) * 0.40);
        }
        self.queue_triangles(base, v);
        for (model_id, points) in [
            (sprite, layer),
            (Sprite::Orb, arc),
            (Sprite::Wand, motes),
            (Sprite::Impact, wave),
        ] {
            if points.is_empty() {
                continue;
            }
            let id = 0x4d41474943000000_u64 + model_id as u64;
            if !self.is_texture_cached(id) {
                let Some(pixels) = model(model_id) else {
                    continue;
                };
                self.upload_texture(
                    gpu,
                    id,
                    SIDE as u32,
                    SIDE as u32,
                    pixels,
                    texture::TextureOptions {
                        srgb: false,
                        sampler_key: texture::SamplerKey {
                            clamp_u: true,
                            clamp_v: true,
                            no_smooth: false,
                        },
                    },
                );
                if *TRACE {
                    eprintln!(
                        "HP2_MAGIC upload {model_id:?}, t={t}, vertices={}",
                        points.len()
                    );
                }
            }
            let overlay = TrianglesDrawRequest {
                cache_id: id,
                poly_flags: flags,
                u_scale: 1.0 / SIDE as f32,
                v_scale: 1.0 / SIDE as f32,
                texture_alpha: alpha,
                diffuse: Some(1.0),
            };
            self.queue_triangles(overlay, &points);
        }
    }
}

#[cfg(test)]
mod tests {
    use super::*;
    #[test]
    fn isolated_effects() {
        for (class, sprite) in [
            ("LumosLightFX", Sprite::Wand),
            ("Flip_fly", Sprite::Orb),
            ("Skurge_fly", Sprite::Orb),
            ("Diffindo_hit", Sprite::Impact),
        ] {
            assert_eq!(classify(&format!("HPParticle.{class}")), Some(sprite));
            let p = model(sprite).unwrap();
            assert_eq!(p.len(), SIDE * SIDE * 4);
            assert!(p.chunks_exact(4).any(|c| c[0] > 160));
            assert_eq!(p[0], 0);
        }
        for c in [
            "Engine.ParticleFX",
            "HPParticle.RainBasic",
            "Other.Flip_hit",
            "HPParticle.SpellTarget",
        ] {
            assert!(classify(c).is_none());
        }
        let _outer = enter("HPParticle.Flip_fly", 1.0);
        {
            let _inner = enter("Engine.ParticleFX", 2.0);
            assert!(ACTIVE.get().is_none());
        }
        assert_eq!(ACTIVE.get(), Some((Sprite::Orb, 1.0)));
    }
}
