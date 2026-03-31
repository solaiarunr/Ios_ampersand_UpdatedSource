//
//  FilterViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import SwiftRangeSlider

class FilterViewController: UIViewController, locationFilterDelegate {
    
    @IBOutlet weak var filterButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    var viewModel = FilterViewModel()
    var filterDetailVC: FilterDetailsViewController?
    var titleArr = ["location", "date_and_time", "pri_range", "category_list"]
    
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    
    var selectedCategoryType = [String]()
    var selectedCategoryname = [String]()
    var settingViewModel = SettingViewModel()
    var filterStruct = FilterData()
    var showAllAmenities = false
    var showAllProperties = false
    var priceRange = ""
    var lat = ""
    var lon = ""
    var dateString = ""
    var startandenddate = ""
    var location = ""
    var didSelect = true
    
    var priceRange_temp = ""
    var lat_temp = ""
    var lon_temp = ""
    var startandenddate_temp = ""
    var location_temp = ""
    var selectedCategoryType_temp = [String]()
    var selectedCategoryname_temp = [String]()
    var resetTap = false
    
    var StartTimeAndDate = ""
    var EndTimeAndDate = ""

    override func viewDidLoad() {
        super.viewDidLoad()
                // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        configUI()
    }
    func configUI() {
        self.appDelegate.getCurrentLocation()
        
        self.priceRange_temp = self.filterStruct.price_range
        self.lat_temp = self.filterStruct.lat
        self.lon_temp = self.filterStruct.lon
        self.startandenddate_temp = self.filterStruct.startandenddates
        self.location_temp = self.filterStruct.location
        self.selectedCategoryType_temp = self.filterStruct.category_type
        self.selectedCategoryname_temp = self.filterStruct.category_name
        
        print("temp Values: \(self.priceRange_temp) \(self.lat_temp) \(self.lon_temp) \(self.startandenddate_temp) \(self.location_temp) \(self.selectedCategoryType_temp) \(self.selectedCategoryname_temp)")

        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        self.navigationController?.customRightBarButtonView(title: Utility().language().value(forKey: "reset") as? String ?? "", fColor: "TitleColor", fontName: /*fontRegular16*/fontsemi16, imageName: "", isLeft: false, vc: self, transparantView: false)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.filterButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "apply_filter")
        self.filterButton.backgroundColor = UIColor(named: "AppColor") ?? .white
        self.filterButton.layer.cornerRadius = 3
        self.tableView.register(UINib(nibName: "GuestTableViewCell", bundle: nil), forCellReuseIdentifier: "GuestTableViewCell")
        self.tableView.register(UINib(nibName: "ListDetailsTableViewCell", bundle: nil), forCellReuseIdentifier: "ListDetailsTableViewCell")
        self.loadAmenities()
        self.loadFilterDatas()
    }
    func loadFilterDatas() {
        self.priceRange = self.filterStruct.price_range
        self.startandenddate = self.filterStruct.startandenddates
        self.location = self.filterStruct.location
        //filter start & end date
//        self.StartTimeAndDate = self.filterStruct.check_in
//        self.EndTimeAndDate = self.filterStruct.check_out
     //   print("self.filterStruct.location: \(self.filterStruct.location)")
        if self.filterStruct.category_type?.count == 0 {
            self.selectedCategoryType.removeAll()
            self.selectedCategoryname.removeAll()
        }
        else {
            self.selectedCategoryType = self.filterStruct.category_type ?? [String]()
            self.selectedCategoryname = self.filterStruct.category_name ?? [String]()
        }
        if self.filterStruct.lat == "" && self.filterStruct.lat == "" {
            self.lat = ""
            self.lon = ""
        }
        else {
            self.lat = self.filterStruct.lat
            self.lon = self.filterStruct.lon
        }
        
        print("temp Values1: \(self.priceRange_temp) \(self.lat_temp) \(self.lon_temp) \(self.startandenddate_temp) \(self.location_temp) \(self.selectedCategoryType_temp) \(self.selectedCategoryname_temp)")
        
        self.tableView.reloadData()
    }
    func loadAmenities() {
        self.settingViewModel.adminlistingproperties(onSuccess: { (success) in
            
            self.tableView.reloadData()
        }, onFailure: { (failure) in
        })
    }

    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 0 {
                //self.navigationController?.popViewController(animated: true)
                if self.resetTap {
                    self.tempfilterStruct()
                }else{
                    self.navigationController?.popViewController(animated: true)
                }
            }else {
                self.resetTap = true
                self.filterStruct.startandenddates = ""
                //FilterDate&Time
                self.filterStruct.check_in = ""
                self.filterStruct.check_out = ""
                self.filterStruct.StartTimeAndDate = ""
                self.filterStruct.EndTimeAndDate = ""
                
                self.filterStruct.price_range = ""
                self.filterStruct.category_type?.removeAll()
                self.filterStruct.category_name?.removeAll()
                self.filterStruct.lon = ""
                self.filterStruct.lat = ""
                self.filterStruct.location = ""
                self.loadFilterDatas()
            }
        }
    }
    
    func tempfilterStruct(){
        print("temp Values2: \(self.priceRange_temp) \(self.lat_temp) \(self.lon_temp) \(self.startandenddate_temp) \(self.location_temp) \(self.selectedCategoryType_temp) \(self.selectedCategoryname_temp)")
        var count = 0
        if self.priceRange_temp != "" {
            count += 1
        }
        
        if self.startandenddate_temp != "" {
            count += 1
            filterStruct.startandenddates = self.startandenddate_temp
        }else {
            filterStruct.startandenddates = ""
        }
        
        if self.selectedCategoryType_temp.count != 0 {
            count += self.selectedCategoryType_temp.count
            filterStruct.category_type = self.selectedCategoryType_temp
            filterStruct.category_name = self.selectedCategoryname_temp
        }else {
            filterStruct.category_type?.removeAll()
            filterStruct.category_name?.removeAll()
        }
        print("self.location:\(self.location_temp)")
        if self.lat_temp != "" && self.lon_temp != ""{
            count += 1
            self.filterStruct.lon = self.lon_temp
            self.filterStruct.lat = self.lat_temp
            self.filterStruct.location = self.location_temp
        }else {
            self.filterStruct.lon = ""
            self.filterStruct.lat = ""
        }
        
        self.filterStruct.price_range = priceRange_temp
        print("count:\(count)")
        filterDetailVC?.updateFilterData(self.filterStruct, count: count)
        self.navigationController?.popViewController(animated: false)
    }
    
    @IBAction func filterButtonAct(_ sender: UIButton) {
        
        //self.filterStruct.list_id = ""
        self.filterStruct.list_name = ""
        
        if didSelect {
            var count = 0
            if priceRange != "" {
                count += 1
            }
            
            if self.startandenddate != "" {
                count += 1
                filterStruct.startandenddates = self.startandenddate
            }else {
                filterStruct.startandenddates = ""
            }
            
            if self.selectedCategoryType.count != 0 {
                count += self.selectedCategoryType.count
                filterStruct.category_type = self.selectedCategoryType
                filterStruct.category_name = self.selectedCategoryname
            }else {
                filterStruct.category_type?.removeAll()
                filterStruct.category_name?.removeAll()
            }
            
            print("self.location:\(self.location)")
            
            if self.lat != "" && self.lon != ""{
                count += 1
                self.filterStruct.lon = self.lon
                self.filterStruct.lat = self.lat
                self.filterStruct.location = self.location
            }else {
                self.filterStruct.lon = ""
                self.filterStruct.lat = ""
            }
            
            self.filterStruct.price_range = priceRange
            print("count:\(count)")
            self.filterDetailVC?.updateFilterData(self.filterStruct, count: count)
            self.navigationController?.popViewController(animated: false)
        }else{
            let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "dropdown_select") as? String ?? "", preferredStyle: .alert)
            let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in

            }
            alert.addAction(action)
            self.present(alert, animated: true, completion: nil)
        }
    }
}
extension FilterViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 40
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView.init(frame: CGRect.init(x: 0, y: 0, width: tableView.frame.width, height: 50))
        headerView.backgroundColor = .clear
        let btn = UIButton()
        btn.frame = CGRect.init(x: 15, y: 0, width: tableView.frame.width - 30, height: 50)
        btn.titleLabel?.font = fontsemi16
        btn.isUserInteractionEnabled = false
        btn.contentHorizontalAlignment = .leading
        btn.titleLabel?.textAlignment = .left
        btn.setTitleColor(UIColor(named: "TitleColor"), for: .normal)
        let titleStr = (Utility().language().value(forKey: self.titleArr[section]) as? String ?? "") 
        btn.setTitle(titleStr, for: .normal)
        headerView.addSubview(btn)
        return headerView
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        if section == 3 {
            return 0.5
        }
        else {
            return 0.5
        }
    }
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
//        if section != 3 {
//            let customView = UIView(frame: CGRect(x: 0, y: 0, width: tableView.frame.width, height: 0.5))
//            customView.backgroundColor = UIColor(named: "divider") ?? .white
//            return customView
//        }
//        else {
            let customView = UIView(frame: CGRect(x: 0, y: 0, width: tableView.frame.width, height: 0.5))
            customView.backgroundColor = UIColor(named: "divider") ?? .white
            return customView
//        }
    }
    @objc func footerButtonAct(_ sender: UIButton) {
            showAllAmenities = !showAllAmenities
            self.tableView.reloadData()
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
         if section == 3 {
            return self.settingViewModel.adminListData?.result.categoryType.count ?? 0
        }
        return 1
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.section == 0 || indexPath.section == 1 || indexPath.section == 2 {
            return UITableView.automaticDimension
        }
        return 50
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return self.titleArr.count
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 || indexPath.section == 1 || indexPath.section == 2 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "GuestTableViewCell") as! GuestTableViewCell
            cell.guestViewAct(index: indexPath)
            cell.actionButton.isHidden = true
            cell.textField.isUserInteractionEnabled = true
            cell.delegate = self
            cell.rangeSlideer.tag  = (indexPath.section * 10) + indexPath.row
            if priceRange == "" {
                cell.rangeSlideer.lowerValue = 0
                cell.rangeSlideer.upperValue = 5000
            }
            else {
                let rangeArr = priceRange.components(separatedBy: "-")
                cell.rangeSlideer.lowerValue = Double(rangeArr.first ?? "") ?? 0
                cell.rangeSlideer.upperValue = Double(rangeArr.last ?? "") ?? 0
                cell.maxPriceLabel.text = "\(Int(cell.rangeSlideer.upperValue))"
                cell.minPriceLabel.text = "\(Int(cell.rangeSlideer.lowerValue))"

            }
            cell.rangeSlideer.addTarget(self, action: #selector(self.valueChangedAct(_:)), for: .valueChanged)
            
            if indexPath.section == 1 {
                cell.actionButton.isHidden = false
                cell.actionButton.isUserInteractionEnabled = true
                cell.actionButton.addTarget(self, action: #selector(showButtonAct), for: .touchUpInside)
                cell.textField.isUserInteractionEnabled = false
                if self.filterStruct.startandenddates != "" {
                    cell.textField.text = self.filterStruct.startandenddates
                }else {
                    cell.textField.text = ""
                }
                
            }else if indexPath.section == 0 {
                if self.location != "" {
                    cell.textField.text = self.location
                }else {
                    cell.textField.text = ""
                }
            }

            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ListDetailsTableViewCell") as! ListDetailsTableViewCell
            
            cell.checkBoxButton.tintColor = UIColor(named: "TitleColor") ?? .white
            cell.checkBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
            
           if indexPath.section == 3 {
               cell.checkBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
               if let categoryType = self.settingViewModel.adminListData?.result.categoryType[indexPath.row] {
                   cell.loadFilterData(title: (self.settingViewModel.adminListData?.result.categoryType[indexPath.row].name ?? ""))
                   if self.selectedCategoryType.contains("\(categoryType.id ?? 0)") {
                       cell.checkBoxButton.setImage(#imageLiteral(resourceName: "primary_checkbox"), for: .normal)
                   }
                   else {
                       cell.checkBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
                   }
               }
            }
            return cell
        }
    }
    
    @objc func showButtonAct(_ sender: UIButton) {
        let pageObj = DatePickerViewController()
        pageObj.delegate = self
        pageObj.filterStruct = self.filterStruct
 //       pageObj.startTimeDate = self.StartTimeAndDate
//        pageObj.endTimeDate = self.EndTimeAndDate
        pageObj.isFormBooking = 2
        self.navigationController?.pushViewController(pageObj, animated: true)
    }

    @objc func valueChangedAct(_ sender: RangeSlider) {
        let sec = sender.tag / 10
        let row = sender.tag % 10
        if let cell = tableView.cellForRow(at: IndexPath(row: row, section: sec)) as? GuestTableViewCell {
            
            cell.minPriceLabel.text = "\(Int(sender.lowerValue))"
            cell.maxPriceLabel.text = "\(Int(sender.upperValue))"
            self.priceRange = "\(sender.lowerValue.roundTo(places:0))-\(sender.upperValue.roundTo(places:0))"
        }
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
       if indexPath.section == 3 {
           if self.selectedCategoryType.count != 0 {
               if self.selectedCategoryType.contains("\(self.settingViewModel.adminListData?.result.categoryType[indexPath.row].id ?? 0)"){
                   let index = self.selectedCategoryType.firstIndex(of: "\(self.settingViewModel.adminListData?.result.categoryType[indexPath.row].id ?? 0)")
                   self.selectedCategoryType.remove(at: index ?? 0)
                   self.selectedCategoryname.remove(at: index ?? 0)
               }else {
                   self.selectedCategoryType.append("\(self.settingViewModel.adminListData?.result.categoryType[indexPath.row].id ?? 0)")
                  self.selectedCategoryname.append("\(self.settingViewModel.adminListData?.result.categoryType[indexPath.row].name ?? "")")
               }
           }else {
               self.selectedCategoryType.append("\(self.settingViewModel.adminListData?.result.categoryType[indexPath.row].id ?? 0)")
              self.selectedCategoryname.append("\(self.settingViewModel.adminListData?.result.categoryType[indexPath.row].name ?? "")")
           }
            self.tableView.reloadData()
        }
    }
    
    func locationFilterAct(filterStruct: FilterData,didSelect:Bool) {
        print("didSelect:\(didSelect)")
        self.didSelect = didSelect
        if didSelect == true{
            self.lat = filterStruct.lat
            self.lon = filterStruct.lon
            self.filterStruct.location = filterStruct.location
            self.location = filterStruct.location
            self.tableView.reloadData()
        }
    }
}
extension Double {
    func roundTo(places:Int) -> Double {
        let divisor = pow(10.0, Double(places))
        return (self * divisor).rounded() / divisor
    }
}

extension FilterViewController : datePickerDelegate {
    func datePickerAct(_ startDate: Date, _ endDate: Date) {
        
    }
    
    func AvailableBlockAct(_ selectedDate: [CalendarBlockModel], calenderModel: CalendarResultModel) {
        
    }
    
    func reviewAndPayData(startDate: String, endDate: String, type: String, bookingTime: String, viewModel: ViewDetailsModel?, guestCount: Int) {
        print("startdate 123: \(startDate)")
        print("endDate 123: \(endDate)")
//        self.StartTimeAndDate = startDate
//        self.EndTimeAndDate = endDate
        self.filterStruct.StartTimeAndDate = startDate
        self.filterStruct.EndTimeAndDate = endDate
        
        let isoDate = startDate
        let isoDate1 = endDate


          let dateFormatter = DateFormatter()
         // dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
        //before "time_region"
        dateFormatter.timeZone = TimeZone.current
        //  dateFormatter.locale = Locale(identifier: "en_US_POSIX") // set locale to reliable US_POSIX
          dateFormatter.dateFormat = "MM/dd/yyyy HH:mm"
          let date = dateFormatter.date(from:isoDate)!
        let date1 = dateFormatter.date(from:isoDate1)!

        let start = date.timeIntervalSince1970
        let end = date1.timeIntervalSince1970
       let start1 = "\(Utility().timeStampWithDateFormat(timeStamp: "\(start)", dateFormat: "EEE, dd MMM yyyy hh:mm aa"))"
        let end1 = "\(Utility().timeStampWithDateFormat(timeStamp: "\(end)", dateFormat: "EEE, dd MMM yyyy hh:mm aa"))"
        self.startandenddate = "\(start1) - \(end1)"
        self.filterStruct.startandenddates = "\(start1) - \(end1)"
        //For Filter StartDate & EndDate
        self.filterStruct.check_in = "\(start)"
        self.filterStruct.check_out = "\(end)"
        print("self.startandenddate: \(self.startandenddate)")
        self.tableView.reloadData()
    }
    
    func clearFilterData(){
        self.filterStruct.startandenddates = ""
        self.filterStruct.check_in = ""
        self.filterStruct.check_out = ""
        self.filterStruct.StartTimeAndDate = ""
        self.filterStruct.EndTimeAndDate = ""
        self.loadFilterDatas()
    }
    
    func filterViewData(_ filterStruct: FilterData, dateFilter: String) {
        self.filterStruct = filterStruct
        self.dateString = dateFilter
        self.tableView.reloadData()
    }
}
