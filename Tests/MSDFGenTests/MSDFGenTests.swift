import Testing
import MSDFGen

@Test func testMSDFGenCBridge() {
    let shape = msdf_createShape()
    #expect(shape != nil)
    msdf_destroyShape(shape)
}
