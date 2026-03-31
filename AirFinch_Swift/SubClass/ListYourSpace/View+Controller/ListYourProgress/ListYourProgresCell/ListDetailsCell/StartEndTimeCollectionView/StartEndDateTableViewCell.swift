//
//  StartEndDateTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 19/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class StartEndDateTableViewCell: UITableViewCell {

    @IBOutlet weak var endDateValLabel: UILabel!
    @IBOutlet weak var endDateTitleLabel: UILabel!
    @IBOutlet weak var startDateValueLabel: UILabel!
    @IBOutlet weak var startDateTitlzeLabel: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        // Initialization code
    }
    func configUI() {
//        self.startDateValueLabel.config(color: UIColor(named: <#T##String#>), font: <#T##UIFont?#>, align: .left, text: "start_date")
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
