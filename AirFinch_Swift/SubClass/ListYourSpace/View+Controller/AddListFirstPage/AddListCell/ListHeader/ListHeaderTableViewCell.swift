//
//  ListHeaderTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 29/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class ListHeaderTableViewCell: UITableViewHeaderFooterView {

    @IBOutlet weak var viewAllButton: UIButton!
    @IBOutlet weak var downArrowImageView: UIImageView!

    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.viewAllButton.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .trailing, title: "show_more")
        self.downArrowImageView.image = #imageLiteral(resourceName: "down_icon")
        self.downArrowImageView.tintColor = UIColor(named: "primary") ?? .white
    }
}
