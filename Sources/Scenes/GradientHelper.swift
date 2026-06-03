import UIKit

/// Creates a gradient UIImage for SceneKit background use.
func makeGradientImage(top: UIColor, bottom: UIColor, height: CGFloat = 300) -> UIImage {
    let size = CGSize(width: 1, height: height)
    return UIGraphicsImageRenderer(size: size).image { ctx in
        let colors = [top.cgColor, bottom.cgColor]
        guard let gradient = CGGradient(
            colorsSpace: CGColorSpaceCreateDeviceRGB(),
            colors: colors as CFArray,
            locations: [0.0, 1.0]
        ) else { return }
        ctx.cgContext.drawLinearGradient(
            gradient,
            start: CGPoint(x: 0, y: 0),
            end: CGPoint(x: 0, y: size.height),
            options: []
        )
    }
}
