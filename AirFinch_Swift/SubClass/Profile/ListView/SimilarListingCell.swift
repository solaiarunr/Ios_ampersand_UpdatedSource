//
//  SimilarListingCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 11/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
protocol similarListingDelegate:class {
    func similarCellTapped(_ listID: String)
}

protocol likeListingDelegate:class {
    func likeCellTapped(_ listID: String)
}

class SimilarListingCell: UITableViewCell {

    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var titleLabel: UILabel!
    var HostListArr = NSArray()
    var result: ExploreResult!
    var simularResult = [ExploreListing]()
    var delegate: similarListingDelegate?
    var likedelegate: likeListingDelegate?

    var tagVal = 0
    var isExplore = 0
    override func awakeFromNib() {
        super.awakeFromNib()
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: semiBold22, align: .left, text: "similar_listings")
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        self.collectionView.register(UINib(nibName: "ListCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ListCollectionViewCell")
        self.dividerView.isHidden = true
        // Initialization code
    }
    func configData(_ profileDataDict: NSMutableDictionary) {
        print(profileDataDict)
        self.isExplore = 0
        if let hostList = profileDataDict.value(forKey: "host_listing") as? NSArray {
            self.HostListArr = hostList
        }
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
    @objc func likeButtonAct(_ sender: UIButton) {
        var listID = ""
        if isExplore == 2 {
            listID = self.simularResult[sender.tag].listId
        }
        else {
            if let listData = self.HostListArr[sender.tag] as? NSDictionary {
                listID = listData["list_id"] as? String ?? "\(listData["list_id"] as? Int ?? 0)"
            }
        }
        likedelegate?.likeCellTapped(listID)
    }
    
    @objc func didButtonAct(_ sender: UIButton) {
        var listID = ""
        if isExplore == 2 {
            listID = self.simularResult[sender.tag].listId
        }
        else {
            if let listData = self.HostListArr[sender.tag] as? NSDictionary {
                listID = listData["list_id"] as? String ?? "\(listData["list_id"] as? Int ?? 0)"
            }
        }
        delegate?.similarCellTapped(listID)
    }
}
extension SimilarListingCell {
    // Load Explore Data
    func configExploreData(tag: Int, resultData: ExploreResult) {
        self.tagVal = tag
        self.isExplore = 1
        self.result = resultData
        if let layout = collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            layout.scrollDirection = .vertical
        }
        self.collectionView.isScrollEnabled = false
        self.collectionView.reloadData()
    }
    func configSimularData(tag: Int, resultData: [ExploreListing]) {
        self.tagVal = tag
        self.isExplore = 2
        self.simularResult = resultData
        self.collectionView.reloadData()
    }
}
extension SimilarListingCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if isExplore == 1 {
            return 4
        }
        else if isExplore == 2 {
            return self.simularResult.count
        }
        else {
            return self.HostListArr.count
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ListCollectionViewCell", for: indexPath) as! ListCollectionViewCell
        cell.didButton.tag = indexPath.item
        cell.likeButton.tag = indexPath.item
        cell.didButton.addTarget(self, action: #selector(self.didButtonAct(_:)), for: .touchUpInside)
        cell.likeButton.addTarget(self, action: #selector(self.likeButtonAct(_:)), for: .touchUpInside)
        if isExplore == 1 {
            if let res = self.result {
                if self.tagVal == 2 {
                    cell.loadRecentData(res.recentView[indexPath.row])
                }
                else if self.tagVal == 3 {
                    cell.loadRecentData(res.recentlyAdded[indexPath.row])
                }
                else if self.tagVal == 5 {
                    cell.loadRecentData(res.featuredListing[indexPath.row])
                }
                else if self.tagVal == 6 {
                    cell.loadRecentData(res.popularListing[indexPath.row])
                }
            }
        }
        else if isExplore == 2 {
            cell.loadRecentData(self.simularResult[indexPath.item])
        }
        else {
            if let listData = self.HostListArr[indexPath.item] as? NSDictionary {
                cell.configData(listData)
            }
        }
        
        return cell
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if isExplore == 1 {
            let cellSize = CGSize(width: (collectionView.bounds.width - 20)/2.0, height: self.collectionView.bounds.height / 2)
            return cellSize
        }
        else {
            let cellSize = CGSize(width: (collectionView.bounds.width - (3 * 10))/1.1, height: self.collectionView.bounds.height)
            return cellSize
        }
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        /*
        var listID = ""
        if isExplore == 2 {
            listID = self.simularResult[indexPath.item].listId
        }
        else {
            if let listData = self.HostListArr[indexPath.item] as? NSDictionary {
                listID = listData["list_id"] as? String ?? "\(listData["list_id"] as? Int ?? 0)"
            }
        }
        delegate?.similarCellTapped(listID)
        */
    }
}
