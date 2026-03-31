//
//  HostListTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 04/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class HostListTableViewCell: UITableViewCell {
    
    @IBOutlet weak var rightButton: UIButton!
    @IBOutlet weak var shadowView: UIView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var statusLabel: UILabel!
    @IBOutlet weak var listImageView: UIImageView!
    @IBOutlet weak var editLabel: UILabel!

    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.shadowView.darkElevationEffect()
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .left, text: "")
        self.statusLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontRegular16, align: .left, text: "")
        self.editLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontRegular16, align: .left, text: "edit_list")
        self.listImageView.specificCornerRadius(radius: 2)
        self.listImageView.image = nil
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            self.rightButton.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
        }
        self.listImageView.contentMode = .scaleAspectFill
    }
    func loadData(_ result: viewResult) {
        if result.listName == "" {
            self.titleLabel.text = result.roomName + " \(Utility().language().value(forKey: "in") as? String ?? "") " + result.country.city
        }
        else {
            self.titleLabel.text = result.listName
        }
        
        self.statusLabel.text = Utility().language().value(forKey: result.status) as? String ?? result.status
        self.listImageView.sd_setImage(with: URL(string: result.photos.first?.imageOrg ?? ""), placeholderImage: nil)
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    override func layoutSubviews() {
        super.layoutSubviews()
//        self.shadowView.darkElevationEffect()
    }
}
