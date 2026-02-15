import CoreImage
import SwiftUI
import UIKit

class ImageProcessingService {
    static let shared = ImageProcessingService()
    
    private let context = CIContext(options: nil)
    
    private init() {}
    
    func applyInvertFilter(to image: UIImage) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        
        let invertFilter = CIFilter(name: "CIColorInvert")
        invertFilter?.setValue(ciImage, forKey: kCIInputImageKey)
        
        guard let outputImage = invertFilter?.outputImage else { return nil }
        
        return renderCIImage(outputImage)
    }
    
    func applyEdgeEnhancement(to image: UIImage) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        
        let edgeFilter = CIFilter(name: "CIEdges")
        edgeFilter?.setValue(ciImage, forKey: kCIInputImageKey)
        edgeFilter?.setValue(3.0, forKey: kCIInputIntensityKey)
        
        guard let outputImage = edgeFilter?.outputImage else { return nil }
        
        return renderCIImage(outputImage)
    }
    
    func applyWoodcutEffect(to image: UIImage) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        
        let contrastFilter = CIFilter(name: "CIColorControls")
        contrastFilter?.setValue(ciImage, forKey: kCIInputImageKey)
        contrastFilter?.setValue(1.5, forKey: kCIInputContrastKey)
        
        guard let contrastedImage = contrastFilter?.outputImage else { return nil }
        
        let invertFilter = CIFilter(name: "CIColorInvert")
        invertFilter?.setValue(contrastedImage, forKey: kCIInputImageKey)
        
        guard let outputImage = invertFilter?.outputImage else { return nil }
        
        return renderCIImage(outputImage)
    }
    
    func applySepiaTone(to image: UIImage, intensity: Double = 0.8) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        
        let sepiaFilter = CIFilter(name: "CISepiaTone")
        sepiaFilter?.setValue(ciImage, forKey: kCIInputImageKey)
        sepiaFilter?.setValue(intensity, forKey: kCIInputIntensityKey)
        
        guard let outputImage = sepiaFilter?.outputImage else { return nil }
        
        return renderCIImage(outputImage)
    }
    
    func applyVignette(to image: UIImage, intensity: Double = 1.0) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        
        let vignetteFilter = CIFilter(name: "CIVignette")
        vignetteFilter?.setValue(ciImage, forKey: kCIInputImageKey)
        vignetteFilter?.setValue(intensity, forKey: kCIInputIntensityKey)
        vignetteFilter?.setValue(10.0, forKey: kCIInputRadiusKey)
        
        guard let outputImage = vignetteFilter?.outputImage else { return nil }
        
        return renderCIImage(outputImage)
    }
    
    func createBlurredToClearAnimation(for image: UIImage, progress: Double) -> UIImage? {
        guard let ciImage = CIImage(image: image) else { return nil }
        
        let blurAmount = max(0, 20.0 * (1.0 - progress))
        
        let blurFilter = CIFilter(name: "CIGaussianBlur")
        blurFilter?.setValue(ciImage, forKey: kCIInputImageKey)
        blurFilter?.setValue(blurAmount, forKey: kCIInputRadiusKey)
        
        guard let outputImage = blurFilter?.outputImage else { return nil }
        
        return renderCIImage(outputImage)
    }
    
    private func renderCIImage(_ ciImage: CIImage) -> UIImage? {
        guard let cgImage = context.createCGImage(ciImage, from: ciImage.extent) else { return nil }
        return UIImage(cgImage: cgImage)
    }
    
    func imageFromPath(_ paths: [CarvingPath], size: CGSize) -> UIImage {
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            UIColor.inkBlack.setFill()
            context.fill(CGRect(origin: .zero, size: size))
            
            UIColor.paperWhite.setStroke()
            
            for path in paths {
                guard path.points.count > 1 else { continue }
                
                let bezierPath = UIBezierPath()
                bezierPath.lineWidth = path.lineWidth
                bezierPath.lineCapStyle = .round
                bezierPath.lineJoinStyle = .round
                
                bezierPath.move(to: path.points[0])
                for i in 1..<path.points.count {
                    bezierPath.addLine(to: path.points[i])
                }
                
                bezierPath.stroke()
            }
        }
    }
    
    func combineImages(background: UIImage, foreground: UIImage, position: CGPoint, scale: CGFloat = 1.0, rotation: Angle = .zero) -> UIImage {
        let size = background.size
        let renderer = UIGraphicsImageRenderer(size: size)
        
        return renderer.image { context in
            background.draw(in: CGRect(origin: .zero, size: size))
            
            let rotatedSize = CGSize(width: foreground.size.width * scale, height: foreground.size.height * scale)
            let drawRect = CGRect(
                x: position.x - rotatedSize.width / 2,
                y: position.y - rotatedSize.height / 2,
                width: rotatedSize.width,
                height: rotatedSize.height
            )
            
            context.cgContext.saveGState()
            context.cgContext.translateBy(x: position.x, y: position.y)
            context.cgContext.rotate(by: rotation.radians)
            context.cgContext.translateBy(x: -position.x, y: -position.y)
            
            foreground.draw(in: drawRect)
            
            context.cgContext.restoreGState()
        }
    }
}
