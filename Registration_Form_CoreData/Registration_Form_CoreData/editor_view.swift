//
//  SwiftUIView.swift
//  Registration_Form_CoreData
//
//  Created by Meghana IOS on 07/12/26.
//
import SwiftUI

#if canImport(UIKit)
import UIKit

struct PhotoEditorView: View {

    private enum CropRatio: String, CaseIterable, Identifiable {
        case square = "1:1"
        case fourThree = "4:3"
        case threeFour = "3:4"
        case wide = "16:9"

        var id: String { rawValue }

        var value: CGFloat {
            switch self {
            case .square: return 1
            case .fourThree: return 4.0 / 3.0
            case .threeFour: return 3.0 / 4.0
            case .wide: return 16.0 / 9.0
            }
        }
    }

    private let sourceImage: UIImage
    private let onSave: (Data) -> Void

    @Environment(\.dismiss) private var dismiss
    @State private var ratio: CropRatio = .square
    @State private var quarterTurns = 0
    @State private var zoom: CGFloat = 1.0
    @State private var baseZoom: CGFloat = 1.0
    @State private var offset: CGSize = .zero
    @State private var lastOffset: CGSize = .zero

    init(imageData: Data, onSave: @escaping (Data) -> Void) {
        self.sourceImage = UIImage(data: imageData) ?? UIImage()
        self.onSave = onSave
    }

    private var cropSize: CGSize {
        let maxWidth: CGFloat = 320
        let maxHeight: CGFloat = 360
        var width = maxWidth
        var height = width / ratio.value
        if height > maxHeight {
            height = maxHeight
            width = height * ratio.value
        }
        return CGSize(width: width, height: height)
    }

    private var rotatedImage: UIImage {
        Self.rotate(sourceImage, quarterTurns: quarterTurns)
    }

    private func clamped(_ value: CGSize) -> CGSize {
        let frame = cropSize
        let imageSize = rotatedImage.size
        guard imageSize.width > 0, imageSize.height > 0 else { return .zero }

        let imageAspect = imageSize.width / imageSize.height
        let cropAspect = frame.width / frame.height
        let fill = imageAspect > cropAspect
            ? CGSize(width: frame.height * imageAspect, height: frame.height)
            : CGSize(width: frame.width, height: frame.width / imageAspect)

        let maxX = max(0, (fill.width * zoom - frame.width) / 2)
        let maxY = max(0, (fill.height * zoom - frame.height) / 2)

        return CGSize(
            width: min(max(value.width, -maxX), maxX),
            height: min(max(value.height, -maxY), maxY)
        )
    }

    private func commitPosition() {
        offset = clamped(offset)
        lastOffset = offset
    }

    private func resetPosition() {
        offset = .zero
        lastOffset = .zero
    }

    private var cropArea: some View {
        Image(uiImage: rotatedImage)
            .resizable()
            .scaledToFill()
            .frame(width: cropSize.width, height: cropSize.height)
            .scaleEffect(zoom)
            .offset(clamped(offset))
            .frame(width: cropSize.width, height: cropSize.height)
            .clipped()
    }

    private var gridOverlay: some View {
        ZStack {
            HStack {
                Spacer()
                Rectangle().fill(.white.opacity(0.5)).frame(width: 0.5)
                Spacer()
                Rectangle().fill(.white.opacity(0.5)).frame(width: 0.5)
                Spacer()
            }
            VStack {
                Spacer()
                Rectangle().fill(.white.opacity(0.5)).frame(height: 0.5)
                Spacer()
                Rectangle().fill(.white.opacity(0.5)).frame(height: 0.5)
                Spacer()
            }
            RoundedRectangle(cornerRadius: 4)
                .stroke(.white, lineWidth: 2)
        }
        .frame(width: cropSize.width, height: cropSize.height)
        .allowsHitTesting(false)
    }

    var body: some View {
        NavigationStack {
            VStack(spacing: 20) {

                cropArea
                    .overlay(gridOverlay)
                    .clipShape(RoundedRectangle(cornerRadius: 4))
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                offset = clamped(
                                    CGSize(
                                        width: lastOffset.width + value.translation.width,
                                        height: lastOffset.height + value.translation.height
                                    )
                                )
                            }
                            .onEnded { _ in
                                commitPosition()
                            }
                    )
                    .simultaneousGesture(
                        MagnificationGesture()
                            .onChanged { value in
                                zoom = min(max(baseZoom * value, 1), 3)
                            }
                            .onEnded { _ in
                                baseZoom = zoom
                                commitPosition()
                            }
                    )

                Picker("Crop Ratio", selection: Binding(
                    get: { ratio },
                    set: { newValue in
                        ratio = newValue
                        resetPosition()
                    }
                )) {
                    ForEach(CropRatio.allCases) { option in
                        Text(option.rawValue).tag(option)
                    }
                }
                .pickerStyle(.segmented)
                .padding(.horizontal)

                HStack {
                    Image(systemName: "minus.magnifyingglass")
                    Slider(value: $zoom, in: 1...3) { editing in
                        if !editing {
                            baseZoom = zoom
                            commitPosition()
                        }
                    }
                    Image(systemName: "plus.magnifyingglass")
                }
                .padding(.horizontal)

                HStack(spacing: 12) {
                    Button {
                        quarterTurns -= 1
                        resetPosition()
                    } label: {
                        Label("Left", systemImage: "rotate.left")
                    }

                    Button {
                        quarterTurns += 1
                        resetPosition()
                    } label: {
                        Label("Right", systemImage: "rotate.right")
                    }

                    Button("Reset") {
                        ratio = .square
                        quarterTurns = 0
                        zoom = 1
                        baseZoom = 1
                        resetPosition()
                    }
                }
                .buttonStyle(.bordered)

                Spacer()
            }
            .padding(.top, 20)
            .navigationTitle("Crop & Edit Photo")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button("Cancel") { dismiss() }
                }
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") { saveEditedPhoto() }
                }
            }
        }
    }

    @MainActor
    private func saveEditedPhoto() {
        let renderer = ImageRenderer(content: cropArea)
        renderer.scale = 3

        if let image = renderer.uiImage,
           let data = image.jpegData(compressionQuality: 0.9) {
            onSave(data)
        }
        dismiss()
    }

    private static func rotate(_ image: UIImage, quarterTurns: Int) -> UIImage {
        let turns = ((quarterTurns % 4) + 4) % 4
        guard turns != 0 else { return image }

        let isSideways = turns % 2 == 1
        let newSize = isSideways
            ? CGSize(width: image.size.height, height: image.size.width)
            : image.size

        return UIGraphicsImageRenderer(size: newSize).image { context in
            let cg = context.cgContext
            cg.translateBy(x: newSize.width / 2, y: newSize.height / 2)
            cg.rotate(by: CGFloat(turns) * .pi / 2)
            image.draw(in: CGRect(
                x: -image.size.width / 2,
                y: -image.size.height / 2,
                width: image.size.width,
                height: image.size.height
            ))
        }
    }
}
#endif
