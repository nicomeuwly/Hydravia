// Makes the press page's film from the full-quality one (60 MB) kept in
// ios-app/docs/videos/gorgee-dabord/, which git ignores: same 1080 x 1920,
// lighter H.264, sound untouched.
// usage: swift captures/encode-film.swift <in.mp4> public/press/hydravia-film-<lang>.mp4 5000000
import AVFoundation
let a = CommandLine.arguments
let asset = AVURLAsset(url: URL(fileURLWithPath: a[1])), out = URL(fileURLWithPath: a[2])
try? FileManager.default.removeItem(at: out)
let v = asset.tracks(withMediaType: .video)[0], s = asset.tracks(withMediaType: .audio)[0]
let r = try! AVAssetReader(asset: asset), w = try! AVAssetWriter(outputURL: out, fileType: .mp4)
w.shouldOptimizeForNetworkUse = true
let ro = AVAssetReaderTrackOutput(track: v, outputSettings: [kCVPixelBufferPixelFormatTypeKey as String: kCVPixelFormatType_420YpCbCr8BiPlanarVideoRange])
let rs = AVAssetReaderTrackOutput(track: s, outputSettings: nil)
let wv = AVAssetWriterInput(mediaType: .video, outputSettings: [AVVideoCodecKey: AVVideoCodecType.h264, AVVideoWidthKey: 1080, AVVideoHeightKey: 1920,
  AVVideoCompressionPropertiesKey: [AVVideoAverageBitRateKey: Int(a[3])!, AVVideoProfileLevelKey: AVVideoProfileLevelH264HighAutoLevel, AVVideoMaxKeyFrameIntervalKey: 120]])
let ws = AVAssetWriterInput(mediaType: .audio, outputSettings: nil, sourceFormatHint: (s.formatDescriptions[0] as! CMFormatDescription))
r.add(ro); r.add(rs); w.add(wv); w.add(ws); r.startReading(); w.startWriting(); w.startSession(atSourceTime: .zero)
let g = DispatchGroup()
for (i, o, q) in [(wv, ro, "v"), (ws, rs, "s")] {
  g.enter()
  i.requestMediaDataWhenReady(on: DispatchQueue(label: q)) {
    while i.isReadyForMoreMediaData {
      if let b = o.copyNextSampleBuffer() { i.append(b) } else { i.markAsFinished(); g.leave(); return }
    }
  }
}
g.wait(); let sem = DispatchSemaphore(value: 0); w.finishWriting { sem.signal() }; sem.wait()
print(w.status.rawValue == 2 ? "ok" : "failed \(String(describing: w.error))")
