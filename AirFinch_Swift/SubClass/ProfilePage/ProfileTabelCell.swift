//
//  ProfileTabelCell.swift
//  AirFinch_Swift
//
//  Created by BTMani on 26/05/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit

class ProfileTabelCell: UITableViewCell {

    @IBOutlet weak var detailLabel: UILabel!
    @IBOutlet weak var listName: UILabel!
    @IBOutlet weak var listIcon: UIImageView!
    @IBOutlet weak var lineView: UIView!
    @IBOutlet weak var contentStackView: UIStackView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.detailLabel.isHidden = true
        // Initialization code
        listName.numberOfLines = 0   // Allow unlimited lines
        listName.lineBreakMode = .byWordWrapping
    }

    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    func configureCellWithDetails(list_name:String)
    {
        listName.text = Utility().language().value(forKey: list_name) as? String ?? ""
        listName.font = regularFont
        listName.textColor = UIColor(named: "TitleColor") ?? .white
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            self.contentStackView.semanticContentAttribute = .forceRightToLeft
        }
        else {
            self.contentStackView.semanticContentAttribute = .forceLeftToRight
        }
    }
}
