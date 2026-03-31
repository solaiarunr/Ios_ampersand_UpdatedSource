//
//  DateViewController.swift
//  TimeView
//
//  Created by Hitasoft on 25/02/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit

class DateViewController: UIViewController {

    @IBOutlet weak var chooseButton: UIButton!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var startTimeLabel: UILabel!
    @IBOutlet weak var endtimeLabel: UILabel!
    var selectedStartTime = 0
    var selectedEndTime = 0
    var timeArray = [12, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 25, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22, 23]
    var timeModelArr = [TimeModel]()
    override func viewDidLoad() {
        super.viewDidLoad()

        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.configUI()
    }
    override func viewWillDisappear(_ animated: Bool) {
        
    }
    func configUI() {
        self.collectionView.register(UINib(nibName: "DateCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "DateCollectionViewCell")
    }
    @IBAction func closeButtonAct(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    @IBAction func chooseButtonAct(_ sender: UIButton) {
    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */

}
extension DateViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return 2
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if section == 0 {
            return 6
        }
        else {
            return 2
        }
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DateCollectionViewCell", for: indexPath) as! DateCollectionViewCell
        cell.loadData(indexPath)
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let cell = collectionView.cellForItem(at: indexPath) as! DateCollectionViewCell
        if indexPath.section == 0 {
            if self.timeModelArr.count > 0 {
                // If Start Time or End Time Already Selected Or Not
                if (self.timeModelArr.filter({$0.startTime == self.timeArray[indexPath.row]}).count > 0) || (self.timeModelArr.filter({$0.endTime == self.timeArray[indexPath.row]}).count > 0)
                {
                    self.timeModelArr.removeAll(where: {(($0.startTime == self.timeArray[indexPath.row]) || ($0.endTime == self.timeArray[indexPath.row]))})
                }
                else {
                    self.updateTimeData(indexPath)
                }
            }
            else {
                self.updateTimeData(indexPath)
            }
        }
        else {
            
        }
    }
    func updateTimeData(_ indexPath: IndexPath) {
        if self.selectedStartTime == 0 {
            self.selectedStartTime = self.timeArray[indexPath.row]
        }
        else {
            if (self.selectedStartTime > self.timeArray[indexPath.row]) {
                self.selectedEndTime = self.selectedStartTime
                self.selectedStartTime = self.timeArray[indexPath.row]
            }
            else {
                self.selectedEndTime = self.timeArray[indexPath.row]
            }
            self.timeModelArr.append(TimeModel(startTime: self.selectedStartTime, endTime: self.selectedEndTime))
        }
    }
}

class TimeModel {
    var startTime: Int!
    var endTime: Int!
    
    init(startTime: Int = 0, endTime: Int = 0) {
        self.startTime = startTime
        self.endTime = endTime
    }
}
