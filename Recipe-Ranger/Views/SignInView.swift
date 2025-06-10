import SwiftUI

struct SignInView: View {
    @Binding var isSignedIn: Bool

    var body: some View {
        ZStack {
            // Full-screen background
            Image("LandingBackground")
                .resizable()
                .scaledToFill()
                .ignoresSafeArea()

            VStack(spacing: 10) {
                // App logo at top
                Image("Logo")
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 300)
                    .padding(.top, 3)
                
                Spacer()
                Spacer()
                Spacer()
                Spacer()
                
                // Google Sign-In button
                Button(action: withAnimation{ {isSignedIn = true }}) {
                    HStack {
                        Image("GoogleLogo") // Add a GoogleIcon asset in Assets.xcassets
                            .resizable()
                            .renderingMode(.original)
                            .frame(width: 24, height: 24)
                        Text("Sign in with Google")
                            .font(.headline)
                    }
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.white)
                    .cornerRadius(8)
                    .shadow(radius: 3)
                }
                .padding(.horizontal)
                
                // Apple Sign-In button
                Button(action: withAnimation{ {isSignedIn = true }}) {
                    HStack {
                        Image(systemName: "applelogo")
                            .font(.title2)
                        Text("Sign in with Apple")
                            .font(.headline)
                    }
                    .foregroundColor(.white)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(Color.black)
                    .cornerRadius(8)
                }
                .padding(.horizontal)
                
                // Continue locally button
                Button(action: withAnimation{ {isSignedIn = true }}) {
                    Text("Continue Fully Locally")
                        .font(.headline)
                        .foregroundColor(.white)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.blue)
                        .cornerRadius(8)
                }
                .padding(.horizontal)

                Spacer()
            }
        }
    }
}

// MARK: - Preview
struct SignInView_Previews: PreviewProvider {
    static var previews: some View {
        // Use a constant binding for previews
        SignInView(isSignedIn: .constant(false))
            .previewDevice("iPhone 16 Pro")
    }
}
