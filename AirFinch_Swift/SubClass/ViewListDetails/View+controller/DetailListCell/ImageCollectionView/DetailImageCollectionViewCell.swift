//
//  DetailImageCollectionViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 05/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class DetailImageCollectionViewCell: UICollectionViewCell {
    @IBOutlet weak var listImageView: UIImageView!
    @IBOutlet weak var listDescLabel: UILabel!
    @IBOutlet weak var listNameLabel: UILabel!
    @IBOutlet weak var detailStackView: UIStackView!
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.listNameLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: UIFont(name: boldFontName, size: 13), align: .left, text: "")
        self.listDescLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular13, align: .left, text: "")
        self.detailStackView.isHidden = true
        self.listImageView.contentMode = .scaleAspectFill
    }
    func loadData(list: ListPhoto?) {
        self.listImageView.sd_setImage(with: URL(string: (list?.imageUrl ?? "")), placeholderImage: nil)
    }
    func loadExploreData(_ imaggURL: String) {
        self.listImageView.sd_setImage(with: URL(string: imaggURL), placeholderImage: nil)
    }
}
