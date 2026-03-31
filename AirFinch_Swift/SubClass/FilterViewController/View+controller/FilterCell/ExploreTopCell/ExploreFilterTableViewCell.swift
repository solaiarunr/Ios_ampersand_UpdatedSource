//
//  ExploreFilterTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 27/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit


protocol didTapof : AnyObject{
    func didAct()
}

class ExploreFilterTableViewCell: UITableViewCell {

    @IBOutlet weak var collectionView: UICollectionView!
    var filterCount = 0
    var filterStruct = FilterData()
    
    var delegate : didTapof?

    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.collectionView.register(UINib(nibName: "NewFilterCell", bundle: nil), forCellWithReuseIdentifier: "NewFilterCell")
    }
    
    func loadData(filterStruct : FilterData){
        self.filterStruct = filterStruct
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        self.collectionView.reloadData()
    }
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
    }
}

extension ExploreFilterTableViewCell : UICollectionViewDelegate,UICollectionViewDataSource,UICollectionViewDelegateFlowLayout{
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 1
    }
    
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.filterCount + 1
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if indexPath.row == 0{
            var title = Utility().language().value(forKey: "all_filters") as? String
            title = "\(title ?? "") - \(self.filterCount)"
    
            let label = UILabel(frame: CGRect.zero)
            label.text = title
            label.sizeToFit()
            return CGSize(width: label.frame.width + 30, height: 45)
            
        }else{
            if self.filterStruct.startandenddates != "" && self.filterStruct.price_range != "" && self.filterStruct.location != ""{
                if indexPath.row == 1{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.startandenddates
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }else if indexPath.row == 2{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.price_range
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }else if indexPath.row == 3{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.location
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }else{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.category_name[indexPath.row - 4].capitalized
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }
            }else if self.filterStruct.startandenddates == "" && self.filterStruct.price_range != "" && self.filterStruct.location != ""{
                if indexPath.row == 1{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.price_range
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }else if indexPath.row == 2{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.location
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }else{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.category_name[indexPath.row - 3].capitalized
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }
            }else if self.filterStruct.startandenddates != "" && self.filterStruct.price_range == "" && self.filterStruct.location != ""{
                if indexPath.row == 1{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.startandenddates
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }else if indexPath.row == 2{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.location
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }else{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.category_name[indexPath.row - 3].capitalized
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }
            }else if self.filterStruct.startandenddates != "" && self.filterStruct.price_range != "" && self.filterStruct.location == ""{
                if indexPath.row == 1{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.startandenddates
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }else if indexPath.row == 2{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.price_range
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }else{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.category_name[indexPath.row - 3].capitalized
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }
            }else if self.filterStruct.startandenddates == "" && self.filterStruct.price_range == "" && self.filterStruct.location != ""{
                if indexPath.row == 1{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.location
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }else{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.category_name[indexPath.row - 2].capitalized
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }
            }else if self.filterStruct.startandenddates != "" && self.filterStruct.price_range == "" && self.filterStruct.location == ""{
                if indexPath.row == 1{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.startandenddates
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }else{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.category_name[indexPath.row - 2].capitalized
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }
            }else if self.filterStruct.startandenddates == "" && self.filterStruct.price_range != "" && self.filterStruct.location == ""{
                if indexPath.row == 1{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.price_range
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }else{
                    let label = UILabel(frame: CGRect.zero)
                    label.text = self.filterStruct.category_name[indexPath.row - 2].capitalized
                    label.sizeToFit()
                    return CGSize(width: label.frame.width + 30, height: 45)
                }
            }else {
                print("self.filterStruct.category_name[indexPath.row - 1].capitalized:\(self.filterStruct.category_name[indexPath.row - 1].capitalized)")
                let label = UILabel(frame: CGRect.zero)
                label.text = self.filterStruct.category_name[indexPath.row - 1].capitalized
                label.sizeToFit()
                return CGSize(width: label.frame.width + 30, height: 45)
            }
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "NewFilterCell", for: indexPath) as! NewFilterCell
        if indexPath.row == 0{
            if self.filterCount == 0{
                var title = Utility().language().value(forKey: "all_filters") as? String
                title = "\(title ?? "")"
                cell.titleLbl.text = title
            }else{
                var title = Utility().language().value(forKey: "all_filters") as? String
                title = "\(title ?? "") - \(self.filterCount)"
                cell.titleLbl.text = title
            }
        }else{
            if self.filterStruct.startandenddates != "" && self.filterStruct.price_range != "" && self.filterStruct.location != ""{
                if indexPath.row == 1{
                    cell.titleLbl.text = self.filterStruct.startandenddates
                }else if indexPath.row == 2{
                    cell.titleLbl.text = self.filterStruct.price_range
                }else if indexPath.row == 3{
                    cell.titleLbl.text = self.filterStruct.location
                }else{
                    cell.titleLbl.text = self.filterStruct.category_name[indexPath.row - 4].capitalized
                }
            }else if self.filterStruct.startandenddates == "" && self.filterStruct.price_range != "" && self.filterStruct.location != ""{
                if indexPath.row == 1{
                    cell.titleLbl.text = self.filterStruct.price_range
                }else if indexPath.row == 2{
                    cell.titleLbl.text = self.filterStruct.location
                }else{
                    cell.titleLbl.text = self.filterStruct.category_name[indexPath.row - 3].capitalized
                }
            }else if self.filterStruct.startandenddates != "" && self.filterStruct.price_range == "" && self.filterStruct.location != ""{
                if indexPath.row == 1{
                    cell.titleLbl.text = self.filterStruct.startandenddates
                }else if indexPath.row == 2{
                    cell.titleLbl.text = self.filterStruct.location
                }else{
                    cell.titleLbl.text = self.filterStruct.category_name[indexPath.row - 3].capitalized
                }
            }else if self.filterStruct.startandenddates != "" && self.filterStruct.price_range != "" && self.filterStruct.location == ""{
                if indexPath.row == 1{
                    cell.titleLbl.text = self.filterStruct.startandenddates
                }else if indexPath.row == 2{
                    cell.titleLbl.text = self.filterStruct.price_range
                }else{
                    cell.titleLbl.text = self.filterStruct.category_name[indexPath.row - 3].capitalized
                }
            }else if self.filterStruct.startandenddates == "" && self.filterStruct.price_range == "" && self.filterStruct.location != ""{
                if indexPath.row == 1{
                    cell.titleLbl.text = self.filterStruct.location
                }else{
                    cell.titleLbl.text = self.filterStruct.category_name[indexPath.row - 2].capitalized
                }
            }else if self.filterStruct.startandenddates != "" && self.filterStruct.price_range == "" && self.filterStruct.location == ""{
                if indexPath.row == 1{
                    cell.titleLbl.text = self.filterStruct.startandenddates
                }else{
                    cell.titleLbl.text = self.filterStruct.category_name[indexPath.row - 2].capitalized
                }
            }else if self.filterStruct.startandenddates == "" && self.filterStruct.price_range != "" && self.filterStruct.location == ""{
                if indexPath.row == 1{
                    cell.titleLbl.text = self.filterStruct.price_range
                }else{
                    cell.titleLbl.text = self.filterStruct.category_name[indexPath.row - 2].capitalized
                }
            }else {
                cell.titleLbl.text = self.filterStruct.category_name[indexPath.row - 1].capitalized
            }
        }
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        self.delegate?.didAct()
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumLineSpacingForSectionAt section: Int) -> CGFloat {
        return 0
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, minimumInteritemSpacingForSectionAt section: Int) -> CGFloat {
        return 5
    }
}
