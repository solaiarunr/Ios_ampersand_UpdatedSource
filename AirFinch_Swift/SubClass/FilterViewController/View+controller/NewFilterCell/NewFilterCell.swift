//
//  NewFilterCell.swift
//  AirFinch_Swift
//
//  Created by HTS on 25/10/23.
//  Copyright © 2023 BTMani. All rights reserved.
//

import UIKit

class NewFilterCell: UICollectionViewCell {
    @IBOutlet weak var fullView : UIView!
    @IBOutlet weak var titleLbl : UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
        self.configUI()
    }
    
    func configUI(){
        self.fullView.cornerViewMiniumRadius()
        self.fullView.backgroundColor = UIColor(named: "accent") ?? .white
        self.titleLbl.config(color: .white, font: regularFont, align: .center, text: "filter")
    }
}
