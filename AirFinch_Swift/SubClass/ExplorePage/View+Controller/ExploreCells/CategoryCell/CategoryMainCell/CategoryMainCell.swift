//
//  CategoryMainCell.swift
//  AirFinch_Swift
//
//  Created by Sivakumar's MacBook Pro on 25/08/23.
//  Copyright © 2023 BTMani. All rights reserved.
//

import UIKit
protocol categoryDelegate {
    func categoryAct(filterStruct: FilterData, title: [String])
}

class CategoryMainCell: UICollectionViewCell {
    
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var lineLbl: UILabel!
    var delegate: categoryDelegate?
    var filterStruct = FilterData()
    
    var adminListData: AdminListCallModel?
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
    }
    func configUI() {
        self.lineLbl.isHidden = true
        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.scrollDirection = .horizontal
        }
        self.collectionView.register(UINib(nibName: "CategoryCell", bundle: nil), forCellWithReuseIdentifier: "CategoryCell")
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        self.collectionView.reloadData()
    }
    
}
extension CategoryMainCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.adminListData?.result.categoryType.count ?? 0
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryCell", for: indexPath) as! CategoryCell
        cell.config(model: self.adminListData?.result.categoryType[indexPath.row])
        self.lineLbl.isHidden = false
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        /*
        let cellSize = CGSize(width: (collectionView.bounds.width - 40)/5.0, height: 95)
        return cellSize
        */
        var title = self.adminListData?.result.categoryType[indexPath.row].name
        let label = UILabel(frame: CGRect.zero)
        label.font = fontRegular12
        label.text = title
        label.sizeToFit()
        print("label.frame.width:\(label.frame.width)")
        if label.frame.width <= 35{
            return CGSize(width: 55, height: 85)
        }else{
            return CGSize(width: label.frame.width + 20, height: 85)
        }
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        self.filterStruct.category_type.removeAll()
        self.filterStruct.category_name.removeAll()
        
        var titleArray = [String]()
        titleArray.removeAll()
        titleArray.append(self.adminListData?.result.categoryType[indexPath.row].name ?? "")
        self.filterStruct.category_type.append("\(self.adminListData?.result.categoryType[indexPath.row].id ?? 0)")
        self.delegate?.categoryAct(filterStruct: filterStruct, title: titleArray)
    }
}
