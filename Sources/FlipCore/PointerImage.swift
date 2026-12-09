import CoreImage

public enum PointerImage {
    /// Places a pointer bitmap on the captured desktop (bottom-left origin).
    /// The bitmap can be any resolution (macOS hands out up to 10x), so it is
    /// sized from the pointer's size in points, which keeps the tip on the hotspot.
    public static func placed(_ bitmap: CIImage, pointSize: CGSize, hotspot: CGPoint,
                              location: CGPoint, screenFrame: CGRect,
                              sourceSize: CGSize) -> CIImage {
        let sx = sourceSize.width / screenFrame.width
        let sy = sourceSize.height / screenFrame.height
        let scaled = bitmap.transformed(by: .init(scaleX: pointSize.width * sx / bitmap.extent.width,
                                                  y: pointSize.height * sy / bitmap.extent.height))
        let x = (location.x - screenFrame.minX - hotspot.x) * sx
        let y = (location.y - screenFrame.minY + hotspot.y - pointSize.height) * sy
        return scaled.transformed(by: .init(translationX: x, y: y))
    }
}
