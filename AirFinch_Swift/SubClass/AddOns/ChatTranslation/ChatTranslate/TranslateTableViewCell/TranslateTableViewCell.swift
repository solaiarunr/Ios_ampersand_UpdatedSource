//
//  TranslateTableViewCell.swift
//  Joysale_Swift
//
//  Created by Arun Andiselvam on 12/5/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit

class TranslateTableViewCell: UITableViewCell {

    @IBOutlet weak var tickicon: UIImageView!
    @IBOutlet weak var LanguageLabel: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
//        tickicon.image = #imageLiteral(resourceName: "checkicon")
        // Initialization code
    }
    func loadData(_ language: Language) {
        self.LanguageLabel.text = language.name
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
