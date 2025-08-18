//
//  ReviewImagePickerView.swift
//  Mot
//
//  Created by 김정윤 on 8/18/25.
//

import SwiftUI
import PhotosUI

struct ReviewImagePickerView<Content: View>: View {
    @Binding var pickerItem: PhotosPickerItem?
    @Binding var selectedImage: UIImage?
    let isEditMode: Bool
    let imageSelected: (Data) -> Void
    @ViewBuilder var imageContent: () -> Content
    
    var body: some View {
        PhotosPicker(selection: $pickerItem, matching: .images) {
            imageContent()
        }
        .onChange(of: pickerItem) { newPhoto in
            guard let newPhoto else { return }
            newPhoto.loadTransferable(type: Data.self) { result in
                switch result {
                case .success(let data):
                    if let data, data.isEnableImage {
                        guard let newImage = UIImage(data: data) else { return }
                        DispatchQueue.main.async {
                            selectedImage = newImage
                            imageSelected(data)
                        }
                    }
                case .failure:
                    print("failed")
                }
            }
        }
        .disabled(!isEditMode)
    }
}
