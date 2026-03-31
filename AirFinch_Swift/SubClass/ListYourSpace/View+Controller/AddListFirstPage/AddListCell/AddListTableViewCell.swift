//
//  AddListTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 29/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class AddListTableViewCell: UITableViewCell {
    
    @IBOutlet weak var deviderView: UIView!
    @IBOutlet weak var listImageView: UIImageView!
    @IBOutlet weak var listDataLabel: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    
    func configUI() {
        self.listDataLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontRegular16, align: .left, text: "")
        self.listImageView.tintColor = UIColor(named: "primary_text") ?? .white
    }
    
    func loadRoomTypeData(roomModel: CategoryTypeModel) {
       
        self.listDataLabel.text = roomModel.name.capitalized
        self.listImageView.sd_setImage(with: URL(string: "\(roomModel.image ?? "")")) { (image, error, cache, url) in
            if error != nil {
                print("error.banner:\(error?.localizedDescription ?? "")")
               
            }
        }
    }
    func loadHomeTypeData(roomModel: HomeTypeModel) {
        if roomModel.name == "House" {
            self.listImageView.image = #imageLiteral(resourceName: "flat_icon")
        }
        else if roomModel.name == "Apartment" {
            self.listImageView.image = #imageLiteral(resourceName: "home_icon")
        }
        else {
            self.listImageView.image = #imageLiteral(resourceName: "bed_and_breakfast")
        }
        self.listDataLabel.text = roomModel.name
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
