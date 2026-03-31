//
//  RoomAndBedsTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 04/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

protocol RoomAndBedDelegate:class {
    func listButtonAct(_ value: String)
}
class RoomAndBedsTableViewCell: UITableViewCell {
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var deviderView: UIView!
    weak var delegate:RoomAndBedDelegate?
    var amenitiesArr = [AmenitiesModel]()
    var result: viewDetailsResut?
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular17, align: .left, text: "location")
        self.collectionView.register(UINib(nibName: "RoomAndBedsCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "RoomAndBedsCollectionViewCell")
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
    }
    func loadData(result: viewDetailsResut, index: Int) {
        self.titleLabel.isHidden = false
        self.deviderView.isHidden = true
        self.titleLabel.isHidden = false
        self.amenitiesArr = result.amenities
        self.collectionView.reloadData()
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
extension RoomAndBedsTableViewCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
            if self.amenitiesArr.count > 0 {
                return 6
            }
            return 0
        }
   
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "RoomAndBedsCollectionViewCell", for: indexPath) as! RoomAndBedsCollectionViewCell
        cell.textLabel.isHidden = false
        cell.listButtonWidthConst.constant = 30
        cell.textLabel.isHidden = true
            if self.amenitiesArr.count > indexPath.row && indexPath.row < 5 {
                cell.loadAmentiesData(amenities: self.amenitiesArr[indexPath.row], index: indexPath.row, count: self.amenitiesArr.count)
            }
            if indexPath.row == 5 {
                cell.listButtonWidthConst.constant = 50
                cell.listButton.setImage(nil, for: .normal)
                if self.amenitiesArr.count > 0 {
                    cell.listButton.setTitle("\(self.amenitiesArr.count)", for: .normal)
                }
                else {
                    cell.listButton.setTitle("+\(self.amenitiesArr.count)", for: .normal)
                }
                cell.listButton.titleLabel?.textAlignment = .right
            }
            if self.amenitiesArr.count < (indexPath.row + 1) && indexPath.row != 5{
                cell.listButton.setTitle("", for: .normal)
                cell.listButton.setImage(nil, for: .normal)
            }
            cell.listButton.addTarget(self, action: #selector(listButtonAct(_:)), for: .touchUpInside)
       
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (self.collectionView.frame.width / 6), height: 30)
       
    }
    @objc func listButtonAct(_ sender: UIButton) {
        delegate?.listButtonAct("amenities")
    }
}
