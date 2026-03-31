//
//  ProfileCell.swift
//  AirFinch_Swift
//
//  Created by Sivakumar's MacBook Pro on 07/09/23.
//  Copyright © 2023 BTMani. All rights reserved.
//

import UIKit

class ProfileCell: UITableViewCell {
    
    
    @IBOutlet weak var fullView: UIView!
    
    
    @IBOutlet weak var nextBtn: UIButton!
    
    @IBOutlet weak var profileLbl: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.profileLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular16, align: .left, text: "verify_your_profile")
        self.fullView.cornerViewMiniumRadius()
    }
}
