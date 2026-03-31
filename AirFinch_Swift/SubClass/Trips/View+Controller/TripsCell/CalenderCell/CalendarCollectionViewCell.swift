//
//  CalendarCollectionViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 13/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class CalendarCollectionViewCell: UICollectionViewCell {
    
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var listNameLabel: UILabel!
    
    let dateComponent = DateComponents()
    var calenderData: CalendarResultModel!
    var dateCount = 30
    var currentDate = 0
    var calendar: Calendar {
        return Utility.calendar
    }
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.collectionView.isUserInteractionEnabled = false
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        self.collectionView.register(UINib(nibName: "DateCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "DateCollectionViewCell")
        self.listNameLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular14, align: .left, text: "")
    }
    
    func loadData(_ calenderData: CalendarResultModel) {
        self.dateCount = calendar.range(of: .day, in: .month, for: Date())!.count
        self.currentDate = calendar.component(.day, from: Date())
        self.listNameLabel.text = calenderData.listName
        self.calenderData = calenderData
        self.collectionView.reloadData()
    }
}
extension CalendarCollectionViewCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.dateCount
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (self.collectionView.frame.width - 5) / 7, height: (self.collectionView.frame.width - 5) / 7)
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DateCollectionViewCell", for: indexPath) as! DateCollectionViewCell
        cell.calenderImageView.isHidden = false
        cell.calenderImageView.image = #imageLiteral(resourceName: "primary_round")
        cell.calenderImageView.tintColor = UIColor(named: "third_text") ?? .white
        cell.dateLabel.isHidden = true
        cell.imageWidthConst.constant = 7

        for booked in self.calenderData.bookedDates {
            print("booked:\(booked)")
            let year = calendar.component(.year, from: Date())
            let month = calendar.component(.month, from: Date())
            let hour = calendar.component(.hour, from: Date())
            let minute = calendar.component(.minute, from: Date())
            let sec = calendar.component(.second, from: Date())
            let curDay = indexPath.item + 1
            let dateComp = DateComponents(year: year, month: month, day: Int(curDay), hour: hour, minute: minute, second: sec)
            
            let currentDate = calendar.date(from: dateComp)!
            let startDate = Date(timeIntervalSince1970: Double(booked.startDate ?? 0))
            let endDate = Date(timeIntervalSince1970: Double(booked.endDate ?? 0))
            /*
            if currentDate >= startDate && currentDate <= endDate {
                cell.calenderImageView.tintColor = UIColor(named: "accent") ?? .white
            }
            */

            if currentDate.onlyDate! >= startDate.onlyDate! && currentDate.onlyDate! <= endDate.onlyDate! {
                cell.calenderImageView.tintColor = UIColor(named: "accent") ?? .white
            }
        }
        if indexPath.item + 1 == self.currentDate {
            print("booked:\("here come")")
            cell.imageWidthConst.constant = 12
            cell.calenderImageView.image = #imageLiteral(resourceName: "black")
            cell.calenderImageView.tintColor = UIColor(named: "TitleColor") ?? .white
        }
        return cell
    }
}
