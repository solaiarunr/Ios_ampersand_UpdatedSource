//
//  ListYourProgressImageTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 01/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class ListYourProgressImageTableViewCell: UITableViewCell {

    @IBOutlet weak var imageCountLabel: UILabel!
    @IBOutlet weak var imageDesLabel: UILabel!
    @IBOutlet weak var viewImageButton: UIButton!
    @IBOutlet weak var previewImageView: UIImageView!
    @IBOutlet weak var checkBoxImageView: UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }

    func configUI() {
        self.imageCountLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "photos")
        self.imageDesLabel.config(color: UIColor(named: "fifth_text") ?? .white, font: fontRegular13, align: .left, text: "image_desc")
        self.viewImageButton.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .trailing, title: "open")
        self.viewImageButton.isUserInteractionEnabled = false
        self.checkBoxImageView.image = #imageLiteral(resourceName: "blank_checkbox")
        self.checkBoxImageView.tintColor = UIColor(named: "primary_text")
        self.previewImageView.image = #imageLiteral(resourceName: "photo_icon")
        self.imageCountLabel.text = " \(Utility().language().value(forKey: "add_photos") as? String ?? "")"
        self.previewImageView.contentMode = .scaleAspectFit
    }

    func loadImage(_ photo: [PhotoModel]) {
        if (photo.count) > 0 {
            self.checkBoxImageView.image = #imageLiteral(resourceName: "primary_checkbox")
            self.checkBoxImageView.tintColor = UIColor(named: "primary_dark")
            self.previewImageView.sd_setImage(with: URL(string: (photo.first?.imageOrg ?? "")), placeholderImage: nil)
            self.imageCountLabel.text = "\(photo.count)" + " \(Utility().language().value(forKey: "photos") as? String ?? "")"
        }
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
}
