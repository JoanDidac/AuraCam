import Foundation
import Photos
import UIKit

class PhotoLibraryManager: ObservableObject {
    static let shared = PhotoLibraryManager()
    
    @Published var permissionGranted = false
    @Published var fetchedAssets: [PHAsset] = []
    
    private init() {
        checkPermissions()
    }
    
    func checkPermissions() {
        let status = PHPhotoLibrary.authorizationStatus(for: .readWrite)
        switch status {
        case .authorized, .limited:
            DispatchQueue.main.async { self.permissionGranted = true }
            self.fetchLatestPhotos()
        case .notDetermined:
            PHPhotoLibrary.requestAuthorization(for: .readWrite) { [weak self] newStatus in
                DispatchQueue.main.async {
                    self?.permissionGranted = (newStatus == .authorized || newStatus == .limited)
                    if self?.permissionGranted == true {
                        self?.fetchLatestPhotos()
                    }
                }
            }
        default:
            DispatchQueue.main.async { self.permissionGranted = false }
        }
    }
    
    func savePhoto(imageData: Data) {
        guard permissionGranted else { return }
        
        PHPhotoLibrary.shared().performChanges({
            let request = PHAssetCreationRequest.forAsset()
            request.addResource(with: .photo, data: imageData, options: nil)
        }) { [weak self] success, error in
            if success {
                print("Successfully saved photo to library.")
                self?.fetchLatestPhotos() // Refresh the gallery
            } else if let error = error {
                print("Error saving photo: \(error.localizedDescription)")
            }
        }
    }
    
    func fetchLatestPhotos() {
        guard permissionGranted else { return }
        
        let fetchOptions = PHFetchOptions()
        fetchOptions.sortDescriptors = [NSSortDescriptor(key: "creationDate", ascending: false)]
        // Limit to recent photos to keep the app lightweight
        fetchOptions.fetchLimit = 50 
        
        let fetchResult = PHAsset.fetchAssets(with: .image, options: fetchOptions)
        
        var assets: [PHAsset] = []
        fetchResult.enumerateObjects { asset, _, _ in
            assets.append(asset)
        }
        
        DispatchQueue.main.async {
            self.fetchedAssets = assets
        }
    }
    
    func deleteAsset(_ asset: PHAsset, completion: @escaping (Bool) -> Void) {
        PHPhotoLibrary.shared().performChanges({
            PHAssetChangeRequest.deleteAssets([asset] as NSArray)
        }) { [weak self] success, error in
            if success {
                self?.fetchLatestPhotos()
            } else if let error = error {
                print("Error deleting asset: \(error.localizedDescription)")
            }
            DispatchQueue.main.async {
                completion(success)
            }
        }
    }
    
    /// Helper to fetch a UIImage from a PHAsset for our Gallery Grid
    func requestImage(for asset: PHAsset, targetSize: CGSize, completion: @escaping (UIImage?) -> Void) {
        let options = PHImageRequestOptions()
        options.isNetworkAccessAllowed = true // Allow fetching from iCloud
        options.deliveryMode = .opportunistic
        
        PHImageManager.default().requestImage(for: asset, targetSize: targetSize, contentMode: .aspectFill, options: options) { image, _ in
            completion(image)
        }
    }
}
