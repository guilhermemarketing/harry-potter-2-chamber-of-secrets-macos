import SwiftUI

struct Night: View {
    static let gold = Color(red: 0.98, green: 0.835, blue: 0.54)
    static let ink = Color(red: 0.040, green: 0.091, blue: 0.118)
    var body: some View {
        ZStack {
            LinearGradient(colors:[Color(red:0.028, green:0.08, blue:0.15), Color(red:0.04, green:0.22, blue:0.255), Color(red:0.17, green:0.40, blue:0.39)], startPoint:.top, endPoint:.bottom)
            Canvas { ctx, size in
                let w = size.width, h = size.height
                for i in 1...101 {
                    let x = (CGFloat(i) * 103.71).truncatingRemainder(dividingBy:w)
                    let y = (CGFloat(i*i) * 87.23).truncatingRemainder(dividingBy:h)
                    if x > 64 && x < w-64 && y > 48 && y < 134 {continue}
                    let r: CGFloat = i % 7 == 0 ? 1.0 : 0.6
                    ctx.fill(Path(ellipseIn:CGRect(x:x,y:y,width:r*2,height:r*2)), with:.color(Self.gold.opacity(0.23 + Double(i%4)*0.14)))
                }
                let stars: [(CGFloat, CGFloat, CGFloat)] = [(54,86,5),(w-52,61,4),(w*0.70,36,3),(w*0.32,35,2.5)]
                for (x,y,r) in stars {
                    var p = Path()
                    p.move(to: CGPoint(x:x,y:y-r*1.4))
                    for (dx,dy) in [(0.2,-0.2),(1.0,0.0),(0.2,0.2),(0.0,1.4),(-0.2,0.2),(-1.0,0.0),(-0.2,-0.2)] {
                        p.addLine(to: CGPoint(x:x+r*dx,y:y+r*dy))
                    }
                    p.closeSubpath()
                    ctx.fill(p, with:.color(Self.gold))
                }
                for j in 0...2 {
                    var p = Path()
                    p.move(to:CGPoint(x:0,y:h))
                    let color = [Color(red:0.07,green:0.25,blue:0.27),Color(red:0.045,green:0.16,blue:0.19),Self.ink][j]
                    let step = CGFloat(6+j*3)
                    for i in 0...Int(w/step+1) {
                        let x = step*CGFloat(i)
                        let height: CGFloat = 0.5+0.5*sin(x/43+CGFloat(j)*2.5)
                        let edge: CGFloat = abs(2*x/w-1)
                        let horizon: CGFloat = h-8-CGFloat(2-j)*10
                        let y: CGFloat = horizon-height*12-edge*edge*edge*39
                        let t = 3 + CGFloat((i*13+j*23)%17) + CGFloat(j*2)
                        p.addLine(to:CGPoint(x:x,y:y))
                        p.addLine(to:CGPoint(x:x+step/2,y:y-t))
                        p.addLine(to:CGPoint(x:x+step,y:y))
                    }
                    p.addLine(to:CGPoint(x:w,y:h))
                    p.closeSubpath()
                    ctx.fill(p, with:.color(color))
                }
            }
            VStack(spacing: 4) {
                Image(systemName:"moon.stars.fill").accessibilityHidden(true).font(.system(size:22)).padding(.bottom, 5)
                Text("Harry Potter").font(.system(size:44, weight:.medium, design:.serif)).tracking(-1)
                Text(LauncherLanguage.current.subtitle).font(.system(size:12, weight:.semibold, design:.serif)).tracking(2.7)
            }
            .foregroundStyle(Self.gold)
            .shadow(color:.black.opacity(0.4),radius:5,y:2)
            .offset(y:-9)
        }
        .accessibilityElement(children:.combine)
    }
}
