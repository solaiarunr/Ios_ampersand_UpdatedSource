//
//  RoomAndBedsCollectionViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 05/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class RoomAndBedsCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var listButtonWidthConst: NSLayoutConstraint!
    @IBOutlet weak var textLabel: UILabel!
    @IBOutlet weak var listButton: UIButton!
    var guestArr = ["guests","bedrooms","beds","bathrooms"]
    var guestImageArr = ["guest","room","bed","bath"]

    override func awakeFromNib() {
        super.awakeFromNib()
        self.customUI()
        // Initialization code
    }
    func customUI() {
        self.textLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontRegular12, align: .center, text: "")
        self.listButton.config(color: UIColor(named: "accent") ?? .white, font: UIFont(name: regularFontName, size: 25), align: .center, title: "")
        self.listButton.tintColor = UIColor(named: "TitleColor") ?? .white
    }
    func loadGuestData(index: Int, result: viewDetailsResut) {
        self.textLabel.isHidden = false
        if index == 0 {
            self.textLabel.text = "\(result.accommodates ?? 0) " + self.guestArr[index]
        }
        else if index == 1 {
            self.textLabel.text = "\(result.bedrooms ?? 0) " + self.guestArr[index]
        }
        else if index == 2 {
            self.textLabel.text = "\(result.beds ?? 0) " + self.guestArr[index]
        }
        else {
            self.textLabel.text = "\(result.bathrooms ?? 0) " + self.guestArr[index]
        }
        
        self.listButton.setTitle("", for: .normal)
        self.listButton.setImage(UIImage(named: self.guestImageArr[index]), for: .normal)
    }
    func loadAmentiesData(amenities: AmenitiesModel, index: Int, count: Int) {
        self.listButton.setTitle("", for: .normal)
        self.listButton.sd_setImage(with: URL(string: amenities.image), for: .normal, placeholderImage: #imageLiteral(resourceName: "bath"), completed: nil)

    }

}
