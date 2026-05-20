import SwiftUI
import Photos

struct ShareSheetView: View {
    let asset: PHAsset
    @Binding var isPresented: Bool
    @State private var imageToShare: UIImage?
    @State private var showNativeShareSheet = false
    
    // Scale up fonts significantly for accessibility
    @ScaledMetric var buttonPadding: CGFloat = 20
    
    var body: some View {
        ZStack {
            Color.black.edgesIgnoringSafeArea(.all)
            
            VStack(spacing: 20) {
                // Header
                HStack {
                    Text("Share Photo")
                        .font(.largeTitle)
                        .fontWeight(.heavy)
                        .foregroundColor(.white)
                        .accessibilityAddTraits(.isHeader)
                    
                    Spacer()
                    
                    Button(action: {
                        isPresented = false
                    }) {
                        Image(systemName: "xmark.circle.fill")
                            .font(.system(size: 40))
                            .foregroundColor(.white)
                    }
                    .accessibilityLabel("Close Share Sheet")
                }
                .padding()
                
                Spacer()
                
                // 1. WhatsApp Button (Deep Link)
                Button(action: {
                    shareToWhatsApp()
                }) {
                    HStack {
                        Image(systemName: "message.fill")
                        Text("Send via WhatsApp")
                    }
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                    .padding(buttonPadding)
                    .frame(maxWidth: .infinity)
                    .background(Color.green)
                    .cornerRadius(15)
                }
                .accessibilityLabel("Send via WhatsApp")
                
                // 2. Family / Native Share Sheet Button
                Button(action: {
                    prepareImageForNativeShare()
                }) {
                    HStack {
                        Image(systemName: "person.2.fill")
                        Text("Share with Family")
                    }
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.black)
                    .padding(buttonPadding)
                    .frame(maxWidth: .infinity)
                    .background(Color.yellow)
                    .cornerRadius(15)
                }
                .accessibilityLabel("Share with Family using Apple Share Sheet")
                
                // 3. Delete Button
                Button(action: {
                    deletePhoto()
                }) {
                    HStack {
                        Image(systemName: "trash.fill")
                        Text("Delete Photo")
                    }
                    .font(.title2)
                    .fontWeight(.bold)
                    .foregroundColor(.white)
                    .padding(buttonPadding)
                    .frame(maxWidth: .infinity)
                    .background(Color.red)
                    .cornerRadius(15)
                }
                .accessibilityLabel("Delete Photo")
                .accessibilityHint("This action will prompt for confirmation.")
                
                Spacer()
            }
            .padding()
        }
        .sheet(isPresented: $showNativeShareSheet) {
            if let image = imageToShare {
                ActivityViewController(activityItems: [image])
            }
        }
        .onAppear {
            AccessibilityManager.shared.speak("Share Sheet opened.")
        }
    }
    
    private func shareToWhatsApp() {
        AccessibilityManager.shared.successHaptic()
        // WhatsApp deep linking for image sharing requires UIActivityViewController with an exclusive extension, 
        // or passing text. For a robust solution, we use the Native Share Sheet since WhatsApp registers there natively.
        // However, if we just want a simple text trigger:
        let urlString = "whatsapp://send?text=Check out this photo I just took!"
        if let url = URL(string: urlString), UIApplication.shared.canOpenURL(url) {
            UIApplication.shared.open(url)
        } else {
            // Fallback to native share if WhatsApp is not installed
            prepareImageForNativeShare()
        }
    }
    
    private func prepareImageForNativeShare() {
        AccessibilityManager.shared.successHaptic()
        // Fetch full size image to share
        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = true
        options.deliveryMode = .highQualityFormat
        
        PHImageManager.default().requestImage(for: asset, targetSize: PHImageManagerMaximumSize, contentMode: .aspectFit, options: options) { image, _ in
            if let image = image {
                self.imageToShare = image
                self.showNativeShareSheet = true
            }
        }
    }
    
    private func deletePhoto() {
        AccessibilityManager.shared.pulseHaptic(intensity: 1.0)
        PhotoLibraryManager.shared.deleteAsset(asset) { success in
            if success {
                AccessibilityManager.shared.speak("Photo deleted.")
                isPresented = false
            }
        }
    }
}

/// Wrapper for UIActivityViewController
struct ActivityViewController: UIViewControllerRepresentable {
    var activityItems: [Any]
    var applicationActivities: [UIActivity]? = nil

    func makeUIViewController(context: Context) -> UIActivityViewController {
        let controller = UIActivityViewController(activityItems: activityItems, applicationActivities: applicationActivities)
        return controller
    }

    func updateUIViewController(_ uiViewController: UIActivityViewController, context: Context) {}
}
