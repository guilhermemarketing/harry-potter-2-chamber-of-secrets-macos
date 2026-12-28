//! Short visual filter on local rotations. No writes to the animation cache,
//! root movement, bone queries, collision geometry or saved state.
use super::{Place, Quat, slerp_quat};
use std::{cell::RefCell, collections::HashMap, sync::LazyLock};

static ENABLED: LazyLock<bool> =
    LazyLock::new(|| std::env::var("HP2_SMOOTH_POSE").as_deref() == Ok("1"));
static TRACE: LazyLock<bool> =
    LazyLock::new(|| std::env::var("HP2_FX_TRACE").as_deref() == Ok("1"));
pub(super) fn enabled() -> bool {
    *ENABLED
}

#[derive(Default)]
struct History {
    time: f32,
    rotations: Vec<Quat>,
}
impl History {
    fn filter(&mut self, t: f32, pose: &mut [Place]) {
        let dt = t - self.time;
        let continuous = self.rotations.len() == pose.len() && (0.0..=0.085).contains(&dt);
        if continuous {
            // Time-based exponential response. Skip discontinuities over 60 degrees.
            let weight = 1.0 - (-dt / 0.016).exp();
            for (bone, prev) in pose.iter_mut().zip(&self.rotations).skip(1) {
                if prev.dot(bone.q).abs() > 0.866 {
                    bone.q = slerp_quat(*prev, bone.q, weight);
                }
            }
        }
        self.rotations.clear();
        self.rotations.extend(pose.iter().map(|b| b.q));
        self.time = t;
    }
}

// Keys are opaque identity tokens and never dereferenced. Discard stale poses
// on a map change, time jump or cache pressure.
type Key = (usize, usize, i32);
thread_local! {
    static POSES:RefCell<HashMap<Key,History>>=RefCell::new(HashMap::new());
}
pub(super) fn smooth(key: Key, t: f32, bones: &mut [Place]) {
    if !t.is_finite() || bones.len() < 3 {
        return;
    }
    POSES.with_borrow_mut(|poses| {
        if poses.len() >= 128 && !poses.contains_key(&key) {
            poses.clear();
        }
        let history = poses.entry(key).or_default();
        if history.rotations.is_empty() && *TRACE {
            eprintln!("HP2_POSE skeleton={} bones={}", key.2, bones.len());
        }
        history.filter(t, bones);
    });
}

#[cfg(test)]
mod tests {
    use super::super::PLACE_IDENTITY;
    use super::*;
    #[test]
    fn visual_pose_keeps_root_and_resets_after_a_cut() {
        let mut state = History::default();
        let mut bones = [PLACE_IDENTITY; 4];
        state.filter(0.0, &mut bones);
        let q = Quat {
            x: 0.0,
            y: 0.0,
            z: 0.2,
            w: 0.96_f32.sqrt(),
        };
        for b in &mut bones {
            b.q = q;
        }
        state.filter(0.016, &mut bones);
        assert_eq!(bones[0].q.z, 0.2);
        assert!((0.11..0.15).contains(&bones[1].q.z));
        bones[1].q = q;
        state.filter(1.0, &mut bones);
        assert_eq!(bones[1].q.z, 0.2);
    }
}
