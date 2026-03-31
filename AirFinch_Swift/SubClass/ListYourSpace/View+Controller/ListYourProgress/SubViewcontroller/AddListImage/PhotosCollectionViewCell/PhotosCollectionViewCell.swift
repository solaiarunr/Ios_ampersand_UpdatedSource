//
//  PhotosCollectionViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 03/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class PhotosCollectionViewCell: UICollectionViewCell {

    @IBOutlet weak var listImageView: UIImageView!
    @IBOutlet weak var cancelButton: UIButton!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.listImageView.image = #imageLiteral(resourceName: "placeholder")
        self.listImageView.contentMode = .scaleAspectFill
        // Initialization code
    }
    func loadData(_ image: UIImage) {
        self.listImageView.image = image
    }
    func loadFromURL(_ imageString: String) {
        self.listImageView.sd_setImage(with: URL(string: imageString), placeholderImage: nil)
    }
}
