//
//  EditAboutCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 17/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class EditAboutCell: UITableViewCell {
    @IBOutlet weak var aboutTitleLabel: UILabel!
    @IBOutlet weak var aboutTextLabel: UILabel!
    @IBOutlet weak var editAboutButton: UIButton!

    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.aboutTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "about_me")
        self.aboutTextLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .left, text: "firstname")
        self.editAboutButton.config(color: UIColor(named: "primary_dark") ?? .white, font: fontRegular18, align: .center, title: "edit_about")
    }
    func loadData(_ profileDataDict: NSMutableDictionary) {
        self.aboutTextLabel.text = profileDataDict.object(forKey: "about_me") as? String ?? ""
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        // Configure the view for the selected state
    }
    
}
