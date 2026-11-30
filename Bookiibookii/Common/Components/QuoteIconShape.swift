import SwiftUI

/// quote(“) 아이콘 벡터 Shape (ic_quote.svg 24×24 viewBox 동일 경로).
/// 공유 이미지(ImageRenderer)로 렌더링할 때 SVG 에셋이 저해상도로 래스터화되어
/// 흐릿하게 깨지는 문제가 있어, 어떤 해상도에서도 선명한 벡터 경로로 그린다.
struct QuoteIconShape: Shape {
    func path(in rect: CGRect) -> Path {
        let scale = min(rect.width, rect.height) / 24
        let originX = rect.midX - 12 * scale
        let originY = rect.midY - 12 * scale
        func pt(_ x: CGFloat, _ y: CGFloat) -> CGPoint {
            CGPoint(x: originX + x * scale, y: originY + y * scale)
        }

        var path = Path()
        path.move(to: pt(18.0003, 18))
        path.addCurve(to: pt(19.0609, 17.5607), control1: pt(18.3981, 18), control2: pt(18.7796, 17.842))
        path.addCurve(to: pt(19.5003, 16.5), control1: pt(19.3422, 17.2794), control2: pt(19.5003, 16.8978))
        path.addLine(to: pt(19.5003, 12.837))
        path.addCurve(to: pt(19.0609, 11.7763), control1: pt(19.5003, 12.4392), control2: pt(19.3422, 12.0576))
        path.addCurve(to: pt(18.0003, 11.337), control1: pt(18.7796, 11.495), control2: pt(18.3981, 11.337))
        path.addLine(to: pt(15.9183, 11.337))
        path.addCurve(to: pt(16.0113, 9.756), control1: pt(15.9183, 10.81), control2: pt(15.9493, 10.283))
        path.addCurve(to: pt(16.4763, 8.268), control1: pt(16.1043, 9.198), control2: pt(16.2593, 8.702))
        path.addCurve(to: pt(17.3148, 7.2435), control1: pt(16.6933, 7.834), control2: pt(16.9728, 7.4925))
        path.addCurve(to: pt(18.6168, 6.825), control1: pt(17.6548, 6.9645), control2: pt(18.0888, 6.825))
        path.addLine(to: pt(18.6168, 4.5))
        path.addCurve(to: pt(16.3368, 5.058), control1: pt(17.7488, 4.5), control2: pt(16.9888, 4.686))
        path.addCurve(to: pt(14.7093, 6.546), control1: pt(15.6893, 5.42531), control2: pt(15.133, 5.93393))
        path.addCurve(to: pt(13.7793, 8.733), control1: pt(14.2827, 7.21972), control2: pt(13.9686, 7.95838))
        path.addCurve(to: pt(13.5003, 11.337), control1: pt(13.5878, 9.58762), control2: pt(13.4942, 10.4612))
        path.addLine(to: pt(13.5003, 16.5))
        path.addCurve(to: pt(13.9396, 17.5607), control1: pt(13.5003, 16.8978), control2: pt(13.6583, 17.2794))
        path.addCurve(to: pt(15.0003, 18), control1: pt(14.2209, 17.842), control2: pt(14.6024, 18))
        path.addLine(to: pt(18.0003, 18))
        path.closeSubpath()
        path.move(to: pt(9.00027, 18))
        path.addCurve(to: pt(10.0609, 17.5607), control1: pt(9.3981, 18), control2: pt(9.77963, 17.842))
        path.addCurve(to: pt(10.5003, 16.5), control1: pt(10.3422, 17.2794), control2: pt(10.5003, 16.8978))
        path.addLine(to: pt(10.5003, 12.837))
        path.addCurve(to: pt(10.0609, 11.7763), control1: pt(10.5003, 12.4392), control2: pt(10.3422, 12.0576))
        path.addCurve(to: pt(9.00027, 11.337), control1: pt(9.77963, 11.495), control2: pt(9.3981, 11.337))
        path.addLine(to: pt(6.91827, 11.337))
        path.addCurve(to: pt(7.01127, 9.756), control1: pt(6.91827, 10.81), control2: pt(6.94927, 10.283))
        path.addCurve(to: pt(7.47627, 8.268), control1: pt(7.10527, 9.198), control2: pt(7.26027, 8.702))
        path.addCurve(to: pt(8.31477, 7.2435), control1: pt(7.69327, 7.834), control2: pt(7.97277, 7.4925))
        path.addCurve(to: pt(9.61677, 6.825), control1: pt(8.65477, 6.9645), control2: pt(9.08877, 6.825))
        path.addLine(to: pt(9.61677, 4.5))
        path.addCurve(to: pt(7.33677, 5.058), control1: pt(8.74877, 4.5), control2: pt(7.98877, 4.686))
        path.addCurve(to: pt(5.70927, 6.546), control1: pt(6.68929, 5.42531), control2: pt(6.13298, 5.93393))
        path.addCurve(to: pt(4.77927, 8.733), control1: pt(5.28269, 7.21972), control2: pt(4.96858, 7.95838))
        path.addCurve(to: pt(4.50027, 11.337), control1: pt(4.58785, 9.58762), control2: pt(4.49425, 10.4612))
        path.addLine(to: pt(4.50027, 16.5))
        path.addCurve(to: pt(4.93961, 17.5607), control1: pt(4.50027, 16.8978), control2: pt(4.65831, 17.2794))
        path.addCurve(to: pt(6.00027, 18), control1: pt(5.22092, 17.842), control2: pt(5.60245, 18))
        path.addLine(to: pt(9.00027, 18))
        path.closeSubpath()
        return path
    }
}
