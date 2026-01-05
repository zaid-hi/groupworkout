//
//  PhotoManager.swift
//  SweatMates
//

import UIKit
import SwiftUI

class PhotoManager {
    static let shared = PhotoManager()

    private let fileManager = FileManager.default
    private var photosDirectory: URL {
        let documentsDirectory = fileManager.urls(for: .documentDirectory, in: .userDomainMask)[0]
        let photosDir = documentsDirectory.appendingPathComponent("WorkoutPhotos")

        // Create directory if it doesn't exist
        if !fileManager.fileExists(atPath: photosDir.path) {
            try? fileManager.createDirectory(at: photosDir, withIntermediateDirectories: true)
        }

        return photosDir
    }

    // MARK: - Save Photo

    func savePhoto(_ image: UIImage) -> String? {
        guard let data = image.jpegData(compressionQuality: 0.8) else { return nil }

        let fileName = "\(UUID().uuidString).jpg"
        let fileURL = photosDirectory.appendingPathComponent(fileName)

        do {
            try data.write(to: fileURL)
            return fileName
        } catch {
            print("Error saving photo: \(error)")
            return nil
        }
    }

    // MARK: - Load Photo

    func loadPhoto(fileName: String) -> UIImage? {
        let fileURL = photosDirectory.appendingPathComponent(fileName)
        guard let data = try? Data(contentsOf: fileURL) else { return nil }
        return UIImage(data: data)
    }

    // MARK: - Delete Photo

    func deletePhoto(fileName: String) {
        let fileURL = photosDirectory.appendingPathComponent(fileName)
        try? fileManager.removeItem(at: fileURL)
    }

    // MARK: - Get All Photos

    func getAllPhotoFileNames() -> [String] {
        guard let fileURLs = try? fileManager.contentsOfDirectory(
            at: photosDirectory,
            includingPropertiesForKeys: nil
        ) else { return [] }

        return fileURLs.map { $0.lastPathComponent }
    }
}
