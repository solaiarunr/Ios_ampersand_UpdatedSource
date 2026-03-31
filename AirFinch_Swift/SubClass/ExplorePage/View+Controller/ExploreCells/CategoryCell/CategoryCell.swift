//
//  CategoryCell.swift
//  AirFinch_Swift
//
//  Created by Sivakumar's MacBook Pro on 25/08/23.
//  Copyright © 2023 BTMani. All rights reserved.
//

import UIKit

class CategoryCell: UICollectionViewCell {
    

    @IBOutlet weak var categoryImage: UIImageView!
    
    @IBOutlet weak var nameLbl: UILabel!
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
    }

    func configUI() {
        
        self.categoryImage.contentMode = .scaleAspectFill
        self.nameLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular12, align: .center, text: "")
        
    }
    func config(model: CategoryTypeModel?) {
        self.nameLbl.text = model?.name
        self.categoryImage.sd_setImage(with: URL(string: "\(model?.image ?? "")")) { (image, error, cache, url) in
            if error != nil {
                print("error.banner:\(error?.localizedDescription ?? "")")
               
            }
        }
    }
}
