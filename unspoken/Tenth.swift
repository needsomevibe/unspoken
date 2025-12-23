import SwiftUI

struct Tenth: View {
    @State private var showModal = false
    @State private var offset = CGSize.zero
    @State private var dragStartLocation: CGPoint? = nil
    @State private var rotationAngle: Angle = .zero
    @State private var anchorPoint: UnitPoint = .center
    @State private var backgroundOpacity: Double = 0
    @State private var cardOffset: CGFloat = 400
    @State private var cardOpacity: Double = 1.0

    var body: some View {
        ZStack {
            VStack {
                Spacer()
                Button {
                    showModal = true
                    cardOpacity = 1.0
                    withAnimation(.spring(response: 0.5, dampingFraction: 0.7)) {
                        backgroundOpacity = 0.5
                        cardOffset = 0
                    }
                } label: {
                    Text("Show")
                        .font(.headline)
                        .padding()
                        .background(Color.blue)
                        .foregroundColor(.white)
                        .cornerRadius(15)
                }
                Spacer()
            }
            .padding()

            if showModal {
                Color.black
                    .opacity(backgroundOpacity)
                    .ignoresSafeArea()
                    .onTapGesture {
                        closeModal()
                    }

                GeometryReader { geometry in
                    let cardWidth = geometry.size.width - 32
                    let cardHeight: CGFloat = 400
                    let initialCardCenterX = geometry.size.width / 2
                    let initialCardCenterY = geometry.size.height / 2
                    ZStack {
                        VStack(spacing: 20) {
                            Text("Cool!")
                                .font(.largeTitle)
                                .fontWeight(.bold)

                            Text("cool")
                                .font(.title3)

                            Spacer()

                            Button {
                                closeModal()
                            } label: {
                                Text("Close")
                                    .font(.headline)
                                    .frame(maxWidth: .infinity)
                                    .padding()
                                    .background(Color.black)
                                    .foregroundColor(.white)
                                    .cornerRadius(15)
                            }
                            .padding(.horizontal)
                            .padding(.bottom, 30)
                        }
                        .padding()
                    }
                    .frame(width: cardWidth, height: cardHeight)
                    .background(Color.white)
                    .cornerRadius(48)
                    .shadow(radius: 10)
                    .rotationEffect(rotationAngle, anchor: anchorPoint)
                    .position(
                        x: initialCardCenterX + offset.width,
                        y: initialCardCenterY + offset.height + cardOffset
                    )
                    .opacity(cardOpacity)
                    .gesture(
                        DragGesture()
                            .onChanged { value in
                                if dragStartLocation == nil {
                                    dragStartLocation = value.startLocation

                                    let cardFrame = CGRect(
                                        x: initialCardCenterX - cardWidth / 2,
                                        y: initialCardCenterY - cardHeight / 2,
                                        width: cardWidth,
                                        height: cardHeight
                                    )

                                    anchorPoint = UnitPoint(
                                        x: (value.startLocation.x - cardFrame.minX) / cardFrame.width,
                                        y: (value.startLocation.y - cardFrame.minY) / cardFrame.height
                                    )
                                }

                                let resistance: CGFloat = calculateYResistance(value.translation.height)
                                let resistedTranslation = CGSize(
                                    width: value.translation.width,
                                    height: value.translation.height * resistance
                                )
                                offset = resistedTranslation

                                let distance = sqrt(pow(offset.width, 2) + pow(offset.height, 2))
                                let maxDistance: CGFloat = 300
                                backgroundOpacity = 0.5 * (1 - min(distance / maxDistance, 0.8))

                                calculateRotation(translation: resistedTranslation)
                            }
                            .onEnded { value in
                                let distance = sqrt(pow(value.translation.width, 2) + pow(value.translation.height, 2))
                                let dragAngleRadians = atan2(value.translation.height, value.translation.width)
                                let dragAngleDegrees = (dragAngleRadians * 180 / .pi + 360).truncatingRemainder(dividingBy: 360)
                                let isUpwardDrag = (dragAngleDegrees >= 240 && dragAngleDegrees <= 300)

                                if distance > 100, !isUpwardDrag {
                                    let resistance = calculateYResistance(value.translation.height)
                                    let vector = CGSize(
                                        width: value.translation.width * 3,
                                        height: value.translation.height * resistance * 3
                                    )

                                    withAnimation(.easeOut(duration: 0.5)) {
                                        offset = vector
                                        rotationAngle = rotationAngle * 1.2
                                        backgroundOpacity = 0
                                        cardOpacity = 0
                                    }

                                    Task {
                                        try? await Task.sleep(nanoseconds: 500_000_000)
                                        await MainActor.run {
                                            showModal = false
                                            offset = .zero
                                            rotationAngle = .zero
                                            dragStartLocation = nil
                                            anchorPoint = .center
                                            backgroundOpacity = 0
                                            cardOffset = 500
                                        }
                                    }
                                } else {
                                    withAnimation(.spring(response: 0.6, dampingFraction: 0.7)) {
                                        offset = .zero
                                        rotationAngle = .zero
                                        backgroundOpacity = 0.5
                                    }

                                    Task {
                                        try? await Task.sleep(nanoseconds: 300_000_000)
                                        await MainActor.run {
                                            dragStartLocation = nil
                                            anchorPoint = .center
                                        }
                                    }
                                }
                            }
                    )
                }
            }
        }
    }

    private func closeModal() {
        withAnimation(.spring(response: 0.7, dampingFraction: 0.7)) {
            backgroundOpacity = 0
            cardOffset = 500
            cardOpacity = 0
        }

        Task {
            try? await Task.sleep(nanoseconds: 500_000_000)
            await MainActor.run {
                showModal = false
                offset = .zero
                rotationAngle = .zero
                dragStartLocation = nil
                anchorPoint = .center
            }
        }
    }

    private func calculateYResistance(_ yTranslation: CGFloat) -> CGFloat {
        if yTranslation < 0 {
            return 1.0 / (1.0 + abs(yTranslation) / 200)
        }
        return 1.0
    }

    private func calculateRotation(translation: CGSize) {
        let dragDistance = sqrt(translation.width * translation.width + translation.height * translation.height)
        let rotationFactor = min(dragDistance / 300, 1.0) * 0.3
        let dragAngle = atan2(translation.height, translation.width)
        rotationAngle = Angle(radians: Double(rotationFactor * sin(dragAngle + .pi / 2)))
    }
}

#Preview {
    Tenth()
}
