import Foundation
import CoreGraphics
import ImageIO
import UniformTypeIdentifiers

let output = URL(fileURLWithPath:CommandLine.arguments[1],isDirectory:true)
let rgb = CGColorSpace(name:CGColorSpace.sRGB)!
func color(_ n:Int, _ a:CGFloat = 1.0) -> CGColor {
    CGColor(srgbRed: CGFloat(n >> 16)/255,green:CGFloat((n >> 8)&255)/255,blue:CGFloat(n&255)/255,alpha:a)
}
for side in [16,32,128,256,512] {
    for scale in 1...2 {
        let n = side*scale
        let c = CGContext(data:nil,width:n,height:n,bitsPerComponent:8,bytesPerRow:0,space:rgb,bitmapInfo:CGImageAlphaInfo.premultipliedLast.rawValue)!
        c.scaleBy(x:CGFloat(n)/1024,y:CGFloat(n)/1024)
        let shape = CGPath(roundedRect:CGRect(x:98,y:98,width:828,height:828),cornerWidth:183,cornerHeight:183,transform:nil)
        c.saveGState()
        c.setShadow(offset:CGSize(width:0,height:-18),blur:36,color:color(0x000000,0.32))
        c.addPath(shape); c.fillPath()
        c.restoreGState()
        c.addPath(shape); c.clip()
        let g = CGGradient(colorsSpace:rgb,colors:[color(0x0a172e),color(0x0a414d),color(0x30877d)] as CFArray,locations:[0,0.64,1])!
        c.drawLinearGradient(g,start:CGPoint(x:512,y:926),end:CGPoint(x:512,y:98),options:[])
        c.setStrokeColor(color(0xffe6b2,0.55));c.setLineWidth(10)
        c.addPath(shape);c.strokePath()
        func star(_ x:CGFloat, _ y:CGFloat, _ r:CGFloat) {
            c.move(to:CGPoint(x:x,y:y+r))
            for (dx,dy) in [(0.17,0.22),(0.76,0.0),(0.17,-0.22),(0.0,-1.0),(-0.17,-0.22),(-0.76,0.0),(-0.17,0.22)] {
                c.addLine(to:CGPoint(x:x+r*dx,y:y+r*dy))
            }
            c.closePath();c.fillPath()
        }
        c.setFillColor(color(0xffde91))
        c.move(to:CGPoint(x:505,y:791))
        c.addCurve(to:CGPoint(x:758,y:452),control1:CGPoint(x:345,y:592),control2:CGPoint(x:540,y:354))
        c.addCurve(to:CGPoint(x:505,y:791),control1:CGPoint(x:539,y:68),control2:CGPoint(x:36,y:625))
        c.fillPath()
        star(642,656,142);star(773,762,44);star(809,567,29);star(232,708,32)
        c.setFillColor(color(0x082531))
        c.move(to:CGPoint(x:80,y:60))
        for i in 0...20 {
            let x = CGFloat(80+44*i), y = CGFloat(140+i*31%57)+pow(abs(x-518)/450,2)*140
            c.addLine(to:CGPoint(x:x,y:y+80))
            c.addLine(to:CGPoint(x:x+22,y:y))
        }
        c.addLine(to:CGPoint(x:960,y:60));c.closePath();c.fillPath()
        let name = "icon_\(side)x\(side)" + (scale == 2 ? "@2x" : "") + ".png"
        let dest = CGImageDestinationCreateWithURL(output.appendingPathComponent(name) as CFURL,UTType.png.identifier as CFString,1,nil)!
        CGImageDestinationAddImage(dest,c.makeImage()!,nil)
        precondition(CGImageDestinationFinalize(dest))
    }
}
