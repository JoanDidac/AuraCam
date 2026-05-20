import SwiftUI
import Photos

struct GalleryView: View {
    @StateObject private var libraryManager = PhotoLibraryManager.shared
    @Environment(\.presentationMode) var presentationMode
    
    @State private var selectedAsset: PHAsset?
    @State private var showShareSheet = false
    
    // Grid configuration: large items for accessibility
    let columns = [
        GridItem(.flexible(), spacing: 10),
        GridItem(.flexible(), spacing: 10)
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                Color.black.edgesIgnoringSafeArea(.all)
                
                if libraryManager.permissionGranted {
                    if libraryManager.fetchedAssets.isEmpty {
                        Text("No photos found.")
                            .font(.title)
                            .foregroundColor(.white)
                    } else {
                        ScrollView {
                            LazyVGrid(columns: columns, spacing: 10) {
                                ForEach(libraryManager.fetchedAssets, id: \.localIdentifier) { asset in
                                    GalleryThumbnail(asset: asset)
                                        .onTapGesture {
                                            selectedAsset = asset
                                            showShareSheet = true
                                        }
                                        .accessibilityLabel("Photo taken \(asset.creationDate?.formatted() ?? "recently")")
                                        .accessibilityHint("Double tap to open share options.")
                                }
                            }
                            .padding(10)
                        }
                    }
                } else {
                    VStack {
                        Text("Photo Library Access Required")
                            .font(.title)
                            .foregroundColor(.white)
                            .padding()
                        
                        Button("Grant Access") {
                            libraryManager.checkPermissions()
                        }
                        .font(.title2)
                        .padding()
                        .background(Color.yellow)
                        .foregroundColor(.black)
                        .cornerRadius(10)
                    }
                }
            }
            .navigationBarTitle("Gallery", displayMode: .inline)
            .navigationBarItems(leading: Button(action: {
                presentationMode.wrappedValue.dismiss()
            }) {
                Image(systemName: "chevron.left.circle.fill")
                    .font(.title)
                    .foregroundColor(.yellow)
            })
            // Use black navigation bar
            .toolbarColorScheme(.dark, for: .navigationBar)
            .toolbarBackground(Color.black, for: .navigationBar)
            .toolbarBackground(.visible, for: .navigationBar)
        }
        .sheet(isPresented: $showShareSheet) {
            if let asset = selectedAsset {
                ShareSheetView(asset: asset, isPresented: $showShareSheet)
            }
        }
        .onAppear {
            libraryManager.fetchLatestPhotos()
            AccessibilityManager.shared.speak("Gallery opened.")
        }
    }
}

struct GalleryThumbnail: View {
    let asset: PHAsset
    @State private var image: UIImage?
    
    var body: some View {
        GeometryReader { geo in
            ZStack {
                if let image = image {
                    Image(uiImage: image)
                        .resizable()
                        .aspectRatio(contentMode: .fill)
                        .frame(width: geo.size.width, height: geo.size.width)
                        .clipped()
                } else {
                    Color.gray
                }
            }
            .frame(width: geo.size.width, height: geo.size.width)
            // High contrast border
            .border(Color.white, width: 4)
        }
        .aspectRatio(1, contentMode: .fit)
        .onAppear {
            // Request a thumbnail sized image
            let size = CGSize(width: 300, height: 300)
            PhotoLibraryManager.shared.requestImage(for: asset, targetSize: size) { result in
                self.image = result
            }
        }
    }
}
