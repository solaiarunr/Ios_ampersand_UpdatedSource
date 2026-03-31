//
//  RoomTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 31/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import DropDown

class RoomTableViewCell: UITableViewCell {

    let dropDown = DropDown()
    let Options = [(Utility().language().value(forKey: "choose_booking_basis") as? String ?? ""),(Utility().language().value(forKey: "hourly_basis") as? String ?? ""),(Utility().language().value(forKey: "nightly_basis") as? String ?? "")]

    @IBOutlet weak var decreaseButton: UIButton!
    @IBOutlet weak var increaseButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "where_to")
    }
    func loadData(titleText: String, count: String, section: Int) {
        self.increaseButton.isUserInteractionEnabled = false
        if section == 0 {
            self.increaseButton.isUserInteractionEnabled = true
            self.decreaseButton.isHidden = false
            self.increaseButton.imageEdgeInsets = UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
            
            self.increaseButton.tag = Int(count) ?? 1
            self.decreaseButton.tag = Int(count) ?? 1
            
            self.increaseButton.setTitle(titleText, for: .normal)
            self.decreaseButton.setTitle(titleText, for: .normal)
            
            self.increaseButton.setTitleColor(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0), for: .normal)
            self.decreaseButton.setTitleColor(#colorLiteral(red: 1, green: 1, blue: 1, alpha: 0), for: .normal)

            self.increaseButton.setImage(#imageLiteral(resourceName: "add_inactive"), for: .normal)
            self.increaseButton.setImage(#imageLiteral(resourceName: "add_icon"), for: .selected)
            self.decreaseButton.setImage(#imageLiteral(resourceName: "minus_inactive"), for: .normal)
            self.decreaseButton.setImage(#imageLiteral(resourceName: "minus_active"), for: .selected)
            self.titleLabel.text = "\(count) " +  (Utility().language().value(forKey: titleText) as? String ?? "")
        }
        else if section == 1{
            self.increaseButton.isUserInteractionEnabled = false
            self.decreaseButton.isHidden = true
            self.increaseButton.setImage(#imageLiteral(resourceName: "download"), for: .normal)
            self.increaseButton.imageEdgeInsets = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
            self.titleLabel.text = Utility().language().value(forKey: titleText) as? String
            self.increaseButton.addTarget(self, action: #selector(dropDownBtnAct), for: .touchUpInside)
            configDropDownView(self.titleLabel)
        }
    }
    @objc func dropDownBtnAct() {
        if dropDown.isHidden == true {
            self.dropDown.show()
        }
        else {
            dropDown.hide()
        }
    }
    func configDropDownView(_ label: UILabel) {
        dropDown.anchorView = label
        dropDown.hide()
        dropDown.dataSource = Options
        dropDown.bottomOffset = CGPoint(x: 0, y:(dropDown.anchorView?.plainView.bounds.height)!)

        dropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            label.text = item
            print("Selected item: \(item) at index: \(index)")
            if index == 1 {
                CreateListModel.shared.duration_type = "perhour"
            }
            else if index == 2{
                CreateListModel.shared.duration_type = "pernight"
            }
            else {
                CreateListModel.shared.duration_type = ""
            }
            
            // Will set a custom width instead of the anchor view width
            self.dropDown.width = label.frame.width
        }
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
