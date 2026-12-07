//
//  WelcomeView.swift
//  Passes
//
//  Created by Martin Ritz on 03.12.2026.
//

import SwiftUI

struct WelcomeView: View {
    @State private var currentPage = 0
    
    @AppStorage("showWelcome") private var showWelcome = true
    
    private func pageOne() -> some View {
        VStack {
            VStack(alignment: .leading, spacing: 8) {
                Text("🎉")
                    .floating(delay: 0)
                    .font(.system(size: 50))
                    .offset(x: -60, y: 225)
                Text("👏🏻")
                    .floating(delay: 1.1)
                    .font(.system(size: 50))
                    .offset(x: 75, y: 75)
                Text("🥳")
                    .floating(delay: 0.6)
                    .font(.system(size: 50))
                    .offset(x: 220, y: 100)
                Image(.appIconSVG)
                    .resizable()
                    .frame(width: 200, height: 200, alignment: .topLeading)
                Text("🍾")
                    .floating(delay: 0.3)
                    .font(.system(size: 50))
                    .offset(x: -45, y: -40)
                Text("🎊")
                    .floating(delay: 0.1)
                    .font(.system(size: 50))
                    .offset(x: 70, y: -50)
                Text("🥂")
                    .floating(delay: 1.2)
                    .font(.system(size: 50))
                    .offset(x: 175, y: -175)
            }
            .frame(maxWidth: .infinity)
            .containerRelativeFrame(.vertical, count: 3, span: 2, spacing: 0)
            .background(Color.appBlue.opacity(0.16))
            .ignoresSafeArea(edges: .top)

            Text("Congrats on getting Passes")
                .font(.appDisplay)
            Text("Save your favorite passes, tickets and loyalty cards. No signup, no tracking.")
                .padding(24)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)
            Spacer()
            Button {
                withAnimation {
                    currentPage = 1
                }
            } label: {
                Text("Continue")
                    .font(.appHeadline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(Color.appBlue, in: RoundedRectangle(cornerRadius: 10))
            }
            .padding(24)
        }
        .padding(.top, -30)
    }

    private func pageTwo() -> some View {
        VStack {
            VStack {
                MiniPassView()
                    .scaleEffect(1.15)
                    .floating(delay: 0)
            }
            .frame(maxWidth: .infinity)
            .containerRelativeFrame(.vertical, count: 2, span: 1, spacing: 0)
            .background(Color.appBlue.opacity(0.16))
            .ignoresSafeArea(edges: .top)

            Text("How it works")
                .font(.appDisplay)
                .padding(.top, -20)
                .padding(24)
                .multilineTextAlignment(.center)
                .fixedSize(horizontal: false, vertical: true)

            VStack(spacing: 24) {
                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "plus")
                        .font(.system(size: 20))
                        .foregroundStyle(Color.appBlue)
                        .frame(width: 36, height: 36)
                        .background(Color.appBlue.opacity(0.16), in: RoundedRectangle(cornerRadius: 10))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Add a pass")
                            .font(.appHeadline)
                            .foregroundStyle(.primary)
                        Text("Tap \(Text(Image(systemName: "plus.circle.fill")).foregroundStyle(Color.appBlue)) and type the number from your card.")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 28)

                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "hand.tap")
                        .font(.system(size: 20))
                        .foregroundStyle(Color(red: 0.235, green: 0.463, blue: 0.192))
                        .frame(width: 36, height: 36)
                        .background(Color(red: 0.235, green: 0.463, blue: 0.192).opacity(0.16), in: RoundedRectangle(cornerRadius: 10))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Tap it")
                            .font(.appHeadline)
                            .foregroundStyle(.primary)
                        Text("The code opens at full screen brightness.")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 28)

                HStack(alignment: .top, spacing: 12) {
                    Image(systemName: "star")
                        .font(.system(size: 20))
                        .foregroundStyle(Color(hex: "#fba904"))
                        .frame(width: 36, height: 36)
                        .background(Color(hex: "#fba904").opacity(0.16), in: RoundedRectangle(cornerRadius: 10))

                    VStack(alignment: .leading, spacing: 4) {
                        Text("Favorites first")
                            .font(.appHeadline)
                            .foregroundStyle(.primary)
                        Text("The pass you use the most appears on Home.")
                    }
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(.horizontal, 28)
            }

            Spacer()

            Button {
                showWelcome = false
            } label: {
                Text("Get started")
                    .font(.appHeadline)
                    .foregroundStyle(.white)
                    .frame(maxWidth: .infinity, minHeight: 56)
                    .background(Color.appBlue, in: RoundedRectangle(cornerRadius: 10))
            }
            .padding(24)
        }
        .padding(.top, -30)
    }
    
    private var pageDots: some View {
        HStack(spacing: 6) {
            ForEach(0..<2, id: \.self) { index in
                Capsule()
                    .fill(index == currentPage ? Color.appBlue : Color.primary.opacity(0.18))
                    .frame(width: index == currentPage ? 18 : 7, height: 7)
            }
        }
        .animation(.easeInOut(duration: 0.25), value: currentPage)
        .accessibilityHidden(true)
    }

    var body: some View {
        TabView(selection: $currentPage) {
            pageOne()
                .tag(0)
            pageTwo()
                .tag(1)
        }
        .tabViewStyle(.page(indexDisplayMode: .never))
        .font(.appBody)
        .ignoresSafeArea(edges: .top)
        .overlay(alignment: .bottom) {
            pageDots
                .padding(.bottom, 104)
        }
    }
}

private struct Floating: ViewModifier {
    let delay: Double
    @State private var up = false
    @Environment(\.accessibilityReduceMotion) private var reduceMotion

    func body(content: Content) -> some View {
        content
            .scaleEffect(up ? 1.1 : 1)
            .offset(y: up ? -6 : 0)
            .onAppear {
                guard !reduceMotion else { return }
                withAnimation(.easeInOut(duration: 1.8).repeatForever(autoreverses: true).delay(delay)) {
                    up = true
                }
            }
    }
}

private extension View {
    func floating(delay: Double = 0) -> some View {
        modifier(Floating(delay: delay))
    }
}

#Preview {
    WelcomeView()
}
