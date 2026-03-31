//
//  AddListTopTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 29/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class AddListTopTableViewCell: UITableViewCell {
    
    @IBOutlet weak var titleLabe: UILabel!
    @IBOutlet weak var listImageView: UIImageView!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.listImageView.contentMode = .scaleAspectFit
        self.titleLabe.config(color: UIColor(named: "primary_text") ?? .white, font: fontsemi25, align: .left, text: "firstname")
    }
    func loadData(title: String, image: UIImage) {
        self.titleLabe.text = title
        self.listImageView.image = image
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
