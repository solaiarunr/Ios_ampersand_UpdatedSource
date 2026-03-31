//
//  DatePickerViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 26/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import DropDown

protocol datePickerDelegate {
    func datePickerAct(_ startDate: Date, _ endDate: Date)
    func AvailableBlockAct(_ selectedDate: [CalendarBlockModel], calenderModel: CalendarResultModel)
    func reviewAndPayData(startDate: String, endDate: String, type: String, bookingTime: String, viewModel: ViewDetailsModel?, guestCount: Int)
    func filterViewData(_ filterStruct: FilterData, dateFilter: String)
    func clearFilterData()
}

class DatePickerViewController: UIViewController, redirectdelegate {
    func datePickerAct() {
        self.navigationController?.popViewController(animated: true)
        let pageObj = ProfilePage()
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    
    @IBOutlet weak var bottomTimeStack: UIStackView!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var chooseButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var startDateView: UIView!
    @IBOutlet weak var endDateView: UIView!
    @IBOutlet weak var startTimeLbl: UILabel!
    @IBOutlet weak var EndTimeLbl: UILabel!
    @IBOutlet weak var startDate: UITextField!
    @IBOutlet weak var endDate: UITextField!
    @IBOutlet weak var calenderView: UIView!
    let startTimePicker = UIDatePicker()
    let endTimePicker = UIDatePicker()
    var startString = ""
    var endString = ""
    
    @IBOutlet weak var startDate_: UITextField!
    @IBOutlet weak var endDate_: UITextField!
    //guestCaleb
    var startDateValue: Date?
    var endDateValue: Date?
    var minimum_hours = 0.0
    var startTimeDate = ""
    var endTimeDate = ""
    var guestcount = 1

    @IBOutlet weak var hideView: UIView!
    @IBOutlet weak var slashImageView: UIImageView!
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var resetButton: UIButton!
    @IBOutlet weak var startDateButton: UIButton!
    @IBOutlet weak var endDateButton: UIButton!
    @IBOutlet weak var titleButton: UIButton!
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var previousButton: UIButton!
    @IBOutlet weak var startEndDateStackView: UIStackView!
    @IBOutlet weak var datePickerView: UIView!
    
    @IBOutlet weak var dividerView: UIView!
    @IBOutlet var weekDayCollectionLabel: [UILabel]!
    var DayArray = ["SUN","MON","TUE","WED","THU","FRI","SAT"]
    
    let dateFormatter = DateFormatter()
    var filterStruct = FilterData()
    var delegate: datePickerDelegate?
    var hourArr = [HoursAvailabletime]()
    var select = true
    var spacialdate = true
    
    var selectedStartDate: Date? {
        didSet {
            //            headerView.selectedStartDate = selectedStartDate
        }
    }
    var startDateIndex: Int?
    var selectedStartMonth: Int?
    var selectedEndMonth: Int?
    
    var selectedEndDate: Date? {
        didSet {
            //            headerView.selectedEndDate = selectedEndDate
        }
    }
    var isPerNight = true
    var isFormBooking = 0
    
    var startDateIndexPath: IndexPath?
    var endDateIndexPath: IndexPath?
    
    var endDateIndex: Int?
    
    var dateFrom: Date?
    var dateTo: Date?
    var today: Date!
    var calendar: Calendar {
        return Utility.calendar
    }
    
    var isLoadingMore = false
    var initialNumberOfMonths = 24
    var subsequentMonthsLoadCount = 12
    var lastNthMonthBeforeLoadMore = 12
    
    var months: [Date]!
    var days: [(days: Int, prepend: Int, append: Int)]!
    
    var detailsModel: ViewDetailsModel?
    
    // isFormBooking == 3
    var calenderModel: CalendarResultModel!
    var selectedDateArr = [CalendarBlockModel]()
    var type = ""
    
    var viewModel = ReviewAndPayViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        self.navigationController?.isNavigationBarHidden = true
        self.configUI()
        // Do any additional setup after loading the view.
    }
    func configUI() {
                
        print("self.selectedStartDate:\(self.selectedStartDate)")
        if isFormBooking == 0 || isFormBooking == 2{
            self.bottomTimeStack.isHidden = false
        }else{
            self.bottomTimeStack.isHidden = true
        }
        startTimePicker.minuteInterval = 30
        endTimePicker.minuteInterval = 30
        self.startDate.delegate = self
        self.endDate.delegate = self
        self.startDate_.delegate = self
        self.endDate_.delegate = self
        
        self.chooseButton.cornerMiniumRadius()
        self.startDateView.darkElevationEffect()
        self.endDateView.darkElevationEffect()
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "")
        self.startTimeLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "start_time")
        self.EndTimeLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "end_time")
        self.dateLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: semiBold22, align: .left, text: "")
//        self.startDate.config(color: UIColor(named: "TitleColor") ?? .white, font: fontsemi16, align: .left, text: "")
//        self.endDate.config(color: UIColor(named: "primary_text") ?? .white, font: fontsemi16, align: .left, text: "")
        self.chooseButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "choose")
        self.chooseButton.backgroundColor = UIColor(named: "AppColor") ?? .white
        self.dateLabel.isHidden = true
        
        
        self.hideView.isHidden = true
        self.saveButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .left, title: "")
        self.saveButton.cornerMiniumRadius()
        self.saveButton.backgroundColor = UIColor(named: "accent") ?? .white
        
        self.resetButton.config(color: UIColor(named: "TitleColor") ?? .white, font: regular17, align: .right, title: "clear")
        self.startDateButton.config(color: UIColor(named: "primary_text") ?? .white, font: regular22, align: .left, title: "start_date")
        self.endDateButton.config(color: UIColor(named: "primary_text") ?? .white, font: regular22, align: .right, title: "end_date")
        
        self.DayArray = Utility().language().value(forKey: "weekdays") as! Array
        
        self.titleButton.config(color: UIColor(named: "primary_text") ?? .white, font: fontRegular18, align: .center, title: "")
        self.titleButton.setTitle("March 2020", for: .normal)
        self.previousButton.tintColor = UIColor(named: "primary_text") ?? .white
        self.nextButton.tintColor = UIColor(named: "primary_text") ?? .white
        for lbl in weekDayCollectionLabel {
            lbl.config(color: UIColor(named: "fifth_text") ?? .white, font: fontRegular12, align: .center, text: "")
            if DayArray.count > lbl.tag {
                lbl.text = DayArray[lbl.tag]
            }
        }
        self.collectionView.register(UINib(nibName: "DateCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "DateCollectionViewCell")
        self.collectionView.register(UINib(nibName: "DateHeaderCollectionViewCell", bundle: nil), forSupplementaryViewOfKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "DateHeaderCollectionViewCell")
        
        self.saveButton.isHidden = true
        if self.isFormBooking == 0 {
//            if (self.detailsModel?.result.durationType ?? "") == "pernight" {
                self.endDateButton.isHidden = false
                self.slashImageView.isHidden = false
//            }
//            else {
//                self.endDateButton.isHidden = true
//                self.slashImageView.isHidden = true
//            }
        }
        else {
            if self.isFormBooking == 2 {
//                self.dateFrom = Date(timeIntervalSince1970: Double(Double(filterStruct.check_in) ?? 0))
//                self.dateTo = Date(timeIntervalSince1970: Double(Double(filterStruct.check_out) ?? 0))
                
                self.selectedStartDate = Date(timeIntervalSince1970: Double(Double(filterStruct.check_in) ?? 0))
                self.selectedEndDate = Date(timeIntervalSince1970: Double(Double(filterStruct.check_out) ?? 0))
                
                let formatter = DateFormatter()
                formatter.dateFormat = "MM/dd/yyyy"
                //formatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
                //before "time_region"
                dateFormatter.timeZone = TimeZone.current
              //  formatter.locale = Locale(identifier: "en_US_POSIX")
                
                let Selectedstarttime = formatter.string(from: self.selectedStartDate!)
                let Selectedendtime = formatter.string(from: self.selectedEndDate!)
                
                self.startString = "\(Selectedstarttime)"
                self.endString = "\(Selectedendtime)"
                
                self.startTimeDate = self.filterStruct.StartTimeAndDate
                self.endTimeDate = self.filterStruct.EndTimeAndDate
                
                self.startDate.text = self.startTimeDate
                self.endDate.text = self.endTimeDate
            }
        }
        if self.isFormBooking == 1 {
            self.resetButton.setTitle("", for: .normal)
        }
        self.loadData()
    }
    @objc func timePickerValueChanged(_ sender: UIDatePicker) {
        let calendar = Calendar.current
        let components = calendar.dateComponents([.hour, .minute], from: sender.date)
        var adjustedMinutes = 0

        if let minute = components.minute {
            if minute >= 30 {
                adjustedMinutes = 30
            } else {
                adjustedMinutes = 0
            }
        }

        if let dateWithAdjustedMinutes = calendar.date(bySetting: .minute, value: adjustedMinutes, of: sender.date) {
            sender.date = dateWithAdjustedMinutes
        }
    }
    @IBAction func clearButtonAct(_ sender: UIButton) {
        if isFormBooking == 3 {
            self.selectedDateArr.removeAll()
            print("log of 4")
            self.collectionView.reloadData()
            self.saveButton.isHidden = true
        }
        else {
            deselectSelectedCells()
            selectedStartDate = nil
            selectedEndDate = nil
            startDateIndexPath = nil
            endDateIndexPath = nil
            self.startTimeDate = ""
            self.endTimeDate = ""
            self.startDate.text = ""
            self.endDate.text = ""
            self.startDateButton.config(color: UIColor(named: "primary_text") ?? .white, font: regular22, align: .left, title: "start_date")
            self.endDateButton.config(color: UIColor(named: "primary_text") ?? .white, font: regular22, align: .right, title: "end_date")
            
            //Apply Filter Btn
            if isFormBooking == 2 {
                self.delegate?.clearFilterData()
                self.startTimeDate = ""
                self.endTimeDate = ""
                self.startDate.text = ""
                self.endDate.text = ""
//                self.saveButton.isHidden = false
//                self.saveButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "apply_filter")
//                
            }
        }
    }
    func initDates() {
        let month = calendar.component(.month, from: today)
        let year = calendar.component(.year, from: today)
        let dateComp = DateComponents(year: year, month: month, day: 1)
        var curMonth = calendar.date(from: dateComp)
        
        months = [Date]()
        days = [(days: Int, prepend: Int, append: Int)]()
        
        for _ in 0..<initialNumberOfMonths {
            months.append(curMonth!)
            let numOfDays = calendar.range(of: .day, in: .month, for: curMonth!)!.count
            let firstWeekDay = calendar.component(.weekday, from: curMonth!.startOfMonth())
            let lastWeekDay = calendar.component(.weekday, from: curMonth!.endOfMonth())

            //days.append((days: numOfDays, prepend: firstWeekDay , append: 7 - lastWeekDay))
            days.append((days: numOfDays, prepend: firstWeekDay - 1 , append: 7 - lastWeekDay))
            
            curMonth = calendar.date(byAdding: .month, value: 1, to: curMonth!)
        }
    }
    
    @IBAction func saveButtonAct(_ sender: UIButton) {
        if isFormBooking == 2 {
            
            let startStamp = Int(self.selectedStartDate?.timeIntervalSince1970 ?? 0)
            let endStamp = Int(self.selectedEndDate?.timeIntervalSince1970 ?? 0)
            
            if let startDate = self.selectedStartDate, let endDate = self.selectedEndDate {
                filterStruct.check_out = "\(endStamp)"
                filterStruct.check_in = "\(startStamp)"
                print("filterStruct.check_out\(filterStruct.check_out)")
                print("filterStruct.check_in\(filterStruct.check_in)")
                let startMonth = calendar.component(.month, from: startDate)
                let endMonth = calendar.component(.month, from: endDate)
                
                let startDay = calendar.component(.day, from: startDate)
                let endDay = calendar.component(.day, from: endDate)
                let dateFilter = startMonth == endMonth ? "\((dateFormatter.shortMonthSymbols[startMonth - 1])) \(startDay) - \(endDay)" : "\((dateFormatter.shortMonthSymbols[startMonth - 1])) \(startDay) - \((dateFormatter.shortMonthSymbols[endMonth - 1])) \(endDay)"
                print("dateFilter -->\(dateFilter)")
                self.delegate?.filterViewData(filterStruct, dateFilter: dateFilter)
                self.navigationController?.popViewController(animated: true)
            }
            else {
                filterStruct.check_out = ""
                filterStruct.check_in = ""
                self.delegate?.filterViewData(filterStruct, dateFilter: "")
                
            }
        }
        else if isFormBooking == 3 {
            self.delegate?.AvailableBlockAct(self.selectedDateArr, calenderModel: self.calenderModel)
        }
        else {
            delegate?.datePickerAct(self.selectedStartDate ?? Date(), self.selectedEndDate ?? Date())
            self.navigationController?.popViewController(animated: true)
        }
    }
    
    func loadData() {
        today = Date()
        initDates()
        
        // put in closure to trigger didSet
      //  ({ selectedStartDate = dateFrom })()
      //  ({ selectedEndDate = dateTo })()
        if selectedStartDate != nil { // && startDateIndex == nil && selectedStartMonth == nil
            let startIndex = findIndexPath(forDate: selectedStartDate!)
            selectedStartMonth = startIndex.0
            startDateIndex = startIndex.1
            if let item = startDateIndex, let sec = selectedStartMonth{
                self.startDateIndexPath = IndexPath(item: item, section: sec)
                self.updateStartAndEndDate(isStartDate: true, date: self.selectedStartDate)
            }
        }
        if selectedEndDate != nil {
            let endIndex = findIndexPath(forDate: selectedEndDate!)
            selectedEndMonth = endIndex.0
            endDateIndex = endIndex.1
            if let item = endDateIndex, let sec = selectedEndMonth  {
                self.endDateIndexPath = IndexPath(item: item, section: sec)
                self.updateStartAndEndDate(isStartDate: false, date: self.selectedEndDate)
            }
        }
        print("log of 5")
        self.collectionView.reloadData()
    }
    func findIndexPath(forDate date: Date) -> (Int?, Int?) {
        var sec: Int? = nil
        var row: Int? = nil
        if let section = months.firstIndex(where: {
            calendar.component(.year, from: $0) == calendar.component(.year, from: date) && calendar.component(.month, from: $0) == calendar.component(.month, from: date)}) {
            let item = days[section].prepend + calendar.component(.day, from: date) - 1
            sec = section
            row = item
            //            indexPath = IndexPath(item: item, section: section)
        }
        return (sec, row)
    }
    @IBAction func closeButtonAct(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
    func guestDismissViewAct() {
//        if (self.detailsModel?.result.durationType ?? "") != "pernight" {
//            self.selectedEndDate = self.selectedStartDate
//        }
        
        if self.spacialdate == false {
            self.selectedEndDate = self.selectedStartDate
        }
        self.hideView.isHidden = true
        //        self.selectedStartDate = nil
        //        self.selectedEndDate = nil
    }
    func guestData(startDate: String, endDate: String, type: String, bookingTime: String, viewModel: ViewDetailsModel?, guestCount: Int)
    {
        DispatchQueue.main.async {
           // self.navigationController?.popViewController(animated: true)
            self.delegate?.reviewAndPayData(startDate: startDate, endDate: endDate, type: type, bookingTime: bookingTime, viewModel: viewModel, guestCount: guestCount)
        }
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
extension DatePickerViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        return months.count
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        
        return days[section].prepend + days[section].days + days[section].append
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let dateData = days[indexPath.section]
        if indexPath.item < dateData.prepend || indexPath.item >= (dateData.prepend + dateData.days) {
            return CGSize(width: (self.collectionView.frame.width) / 7, height: 0)
        }
        return CGSize(width: (self.collectionView.frame.width) / 7, height: (self.collectionView.frame.width) / 7)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, referenceSizeForHeaderInSection section: Int) -> CGSize {
        return CGSize(width: (self.collectionView.frame.width), height: 50)
    }
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let header = collectionView.dequeueReusableSupplementaryView(ofKind: UICollectionView.elementKindSectionHeader, withReuseIdentifier: "DateHeaderCollectionViewCell", for: indexPath) as! DateHeaderCollectionViewCell
        let monthData = months[indexPath.section]
        let curYear = calendar.component(.year, from: today)
        let year = calendar.component(.year, from: monthData)
        let month = calendar.component(.month, from: monthData)
        header.monthLabel.text = "\(dateFormatter.shortMonthSymbols[month - 1]) \(year)"
        return header
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DateCollectionViewCell", for: indexPath) as! DateCollectionViewCell
        print("wwe laka")
        configure(cell: cell, withIndexPath: indexPath)
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, shouldSelectItemAt indexPath: IndexPath) -> Bool {
        let cell = collectionView.cellForItem(at: indexPath) as! DateCollectionViewCell
        if isFormBooking == 0 {
            return (cell.type.contains(.Date) && !cell.type.contains(.DisableDate) && !cell.type.contains(.BlockedDate))
        }else {
            return (cell.type.contains(.Date) && !cell.type.contains(.DisableDate))
        }
        
    }
    func collectionView(_ collectionView: UICollectionView, willDisplay cell: UICollectionViewCell, forItemAt indexPath: IndexPath) {
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        
        let cell = collectionView.cellForItem(at: indexPath) as! DateCollectionViewCell

        cell.type.insert(.Selected)

        let selectedMonth = months[indexPath.section]
        
        let year = calendar.component(.year, from: selectedMonth)
        let month = calendar.component(.month, from: selectedMonth)
        
        let dateComp = DateComponents(year: year, month: month, day: Int(cell.dateLabel.text!))
        let selectedDate = calendar.date(from: dateComp)!
        
        print("selected of label text:\(cell.dateLabel.text!)")
        print("selected of dateComp:\(dateComp)")
        print("selected of Date:\(selectedDate)")
        print("selected of Date timeIntervalSince1970:\(selectedDate.timeIntervalSince1970)")
        print("selected of StartDate:\(selectedStartDate)")
        print("selected of selectedEndDate:\(selectedEndDate)")
        
        if isFormBooking == 3 {
        
            if self.selectedDateArr.contains(where: {($0.startDate ?? 0) == Int(selectedDate.timeIntervalSince1970)}) {
                cell.type.remove([.Selected])
            }
            else {
                if calenderModel != nil, let model = self.calenderModel.calendar.filter({$0.startDate == Int(selectedDate.timeIntervalSince1970)}).first {
                    self.selectedDateArr.append(CalendarBlockModel(date: Int(selectedDate.timeIntervalSince1970),  listStatus: model.listStatus, price: model.price, notes: model.notes))
                }
                else {
                    self.selectedDateArr.append(CalendarBlockModel(date: Int(selectedDate.timeIntervalSince1970),  listStatus: "default", price: self.calenderModel.price, notes: ""))
                    
                }
                cell.type.insert(.Selected)
                self.saveButton.isHidden = false
                self.saveButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "edit")
                
            }
            
        }

        //else if (selectedStartDate == nil || (selectedEndDate == nil && selectedDate <= selectedStartDate!)){
        else if (selectedStartDate == nil || (selectedEndDate == nil && selectedDate <= selectedStartDate!)){
            print("come here of first")
            if startDateIndexPath != nil, let prevStartCell = collectionView.cellForItem(at: startDateIndexPath!) as? DateCollectionViewCell {
                prevStartCell.type.remove(.Selected)
                prevStartCell.configureCell()
                collectionView.deselectItem(at: startDateIndexPath!,  animated: false)
            }
            selectedStartDate = selectedDate
            startDateIndexPath = indexPath
            
            updateStartAndEndDate(isStartDate: true, date: self.selectedStartDate)
        } else if selectedEndDate == nil {
            print("come here of second")
            selectedEndDate = selectedDate
            endDateIndexPath = indexPath
        
            updateStartAndEndDate(isStartDate: false, date: self.selectedEndDate)
            
            // loop through cells in between selected dates and select them
            selectInBetweenCells()
        }
        else {
            print("come here of third")
            // deselect previously selected cells
            deselectSelectedCells()
            
            selectedStartDate = selectedDate
            selectedEndDate = nil
            
            startDateIndexPath = indexPath
            endDateIndexPath = nil
            
            if let newStartCell = collectionView.cellForItem(at: startDateIndexPath!) as? DateCollectionViewCell {
                newStartCell.type.insert(.Selected)
                newStartCell.configureCell()
            }
            updateStartAndEndDate(isStartDate: true, date: self.selectedStartDate)
        }
        if self.isFormBooking == 0 {
            if isEditedDate(indexPath: indexPath).0 {
                if isEditedDate(indexPath: indexPath).1 == "available"{
                    self.spacialdate = false
                }
            }else {
                self.spacialdate = true
            }
        }
        cell.configureCell()
        updateSelectedUI()
    }
    func updateSelectedUI() {
        self.hideView.isHidden = true
        if isFormBooking == 0 || isFormBooking == 2 {
            //newcondition but actually same code vera page ku pogama same page la handle panirukean cliet changes
                 /*
                //            if (self.detailsModel?.result.durationType ?? "") == "pernight" {
                if self.selectedStartDate != nil{
                    self.hideView.isHidden = false
                    let pageObj = GuestCalenderViewController()
                    pageObj.popoverPresentationController?.delegate = self
                    pageObj.delegate = self
                    pageObj.detailsModel = self.detailsModel
                    pageObj.startDate = self.selectedStartDate
                    if self.selectedEndDate == nil {
                        pageObj.endDate = self.selectedStartDate
                    }else {
                        pageObj.endDate = self.selectedEndDate
                    }
                    pageObj.minimum_hours = self.detailsModel?.result.minimumStay ?? 0
                    print("self.selectedStartDate : \(self.selectedStartDate)")
                    print("self.selectedEndDate : \(self.selectedEndDate)")
                    pageObj.type = self.type
                    pageObj.calenderVC = self
                    pageObj.modalPresentationStyle = .custom
                    self.navigationController?.present(pageObj, animated: true, completion: nil)
                }
                //                else if self.selectedStartDate != nil {
                //                    self.updateMinMaxDate()
                //                }
                //            }
                //            else {
                //                if self.selectedStartDate != nil {
                //                    self.hourlyAvailableTime()
                //                    if self.hourArr.count > 0 {
                //                        self.selectedEndDate = self.selectedStartDate
                //                        self.hideView.isHidden = false
                //                        let pageObj = GuestCalenderViewController()
                //                        pageObj.popoverPresentationController?.delegate = self
                //                        pageObj.type = self.type
                //                        pageObj.detailsModel = self.detailsModel
                //                        pageObj.startDate = self.selectedStartDate
                //                        pageObj.endDate = self.selectedStartDate
                //                        pageObj.modalPresentationStyle = .custom
                //                        pageObj.calenderVC = self
                //                        self.navigationController?.present(pageObj, animated: true, completion: nil)
                //                    }
                //                    else {
                //                        self.selectedStartDate = nil
                //                        self.selectedEndDate = nil
                //                        self.view.makeToast(Utility().language().value(forKey: "no_hours_available") as? String ?? "no_hours_available")
                //                    }
                //                }
                //            }
 
                */
            
            if self.selectedStartDate != nil{
                print("self.selectedStartDate_updateSelected:\(self.selectedStartDate)")
                self.startDateValue = self.selectedStartDate
                
                //Remove Start & End DateTime while change date
                self.startString = ""
                self.endString = ""
                self.startTimeDate = ""
                self.endTimeDate = ""
                self.startDate.text = ""
                self.endDate.text = ""
                
                if self.selectedEndDate == nil {
                    self.endDateValue = self.selectedStartDate
                }else {
                    self.endDateValue = self.selectedEndDate
                }
                self.minimum_hours = Double(self.detailsModel?.result.minimumStay ?? 0)
                print("self.minimum_hours:\(self.minimum_hours)")
                
                if let hourval = self.detailsModel?.result.hoursAvailabletime {
                    var hourlyValue = hourval
                    if let bookedTime = self.detailsModel?.result.bookedDates {
                        for book in bookedTime {
                            if book.hoursAvailabletime.count > 0 {
                                let bookingStart = Date(timeIntervalSince1970: Double(book.startdate))
                                if self.startDateValue == bookingStart {
                                    hourlyValue = book.hoursAvailabletime
                                    break
                                }
                                else {
                                    if self.startDateValue == bookingStart {
                                        hourlyValue = [HoursAvailabletime]()
                                    }
                                }
                            }
                        }
                    }
                    self.hourArr.removeAll()
                    let dateFormatter = DateFormatter()
                   // dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
                    //before "time_region"
                    dateFormatter.timeZone = TimeZone.current
                    dateFormatter.dateFormat = "YYYY-MM-dd"
                    
                    let currentDate = dateFormatter.string(from: Date())
                    for hours in hourlyValue {
                        if dateFormatter.string(from: (self.startDateValue ?? Date())) == currentDate {
                            let time = hours.time.components(separatedBy: "-")
                            let dateFormatterGet = DateFormatter()
                           // dateFormatterGet.timeZone = TimeZone(abbreviation: "GMT+0:00")
                            //before "time_region"
                            dateFormatter.timeZone = TimeZone.current
                           // dateFormatterGet.locale = Locale(identifier: "en_US_POSIX")
                            dateFormatterGet.dateFormat = "YYYY-MM-dd hh:mm a"
                            let currentDate = Date()
                            let timezoneOffset =  TimeZone.current.secondsFromGMT()
                            let epochDate = currentDate.timeIntervalSince1970
                            let timezoneEpochOffset = (epochDate + Double(timezoneOffset))
                            let timeZoneOffsetDate = Date(timeIntervalSince1970: timezoneEpochOffset)
                            let year = calendar.component(.year, from: timeZoneOffsetDate)
                            let month = calendar.component(.month, from: timeZoneOffsetDate)
                            let day = calendar.component(.day, from: timeZoneOffsetDate)
                            
                            let dateAsString = time.first ?? "00:00 AM"
                            let dateFormatter = DateFormatter()
                            dateFormatter.dateFormat = "h:mm a"
                          //  dateFormatter.locale = Locale(identifier: "en_US_POSIX") // fixes nil if device time in 24 hour format
                            let date11 = dateFormatter.date(from: dateAsString)
                            
                            dateFormatter.dateFormat = "HH:mm"
                            let date24 = dateFormatter.string(from: date11!)
                            
                            let timearray1 = date24.components(separatedBy: ":")
                            let dateComp = DateComponents(year: year, month: month, day: day, hour: Int(timearray1.first ?? ""), minute: Int(timearray1.last ?? ""))
                            let startDate = calendar.date(from: dateComp)
                            //                    let diffInHours = calendar.dateComponents([.hour], from: timeZoneOffsetDate, to: startDate ?? Date()).hour
                            //                    print("diffInHours:: \(diffInHours ?? 0)")
                            //                    if (diffInHours ?? 0) > 0 {
                            //                        self.hourArr.append(hours)
                            //                    }
                            let diffInHours = calendar.dateComponents([.minute], from: timeZoneOffsetDate, to: startDate ?? Date()).minute
                            print("diffInHours:: \(diffInHours ?? 0)")
                            if (diffInHours ?? 0) > 0 {
                                self.hourArr.append(hours)
                            }
                        }
                        else {
                            self.hourArr.append(hours)
                        }
                    }
                }
                
                let dateForm = DateFormatter()
                let formatter = DateFormatter()
                formatter.dateFormat = "MM/dd/yyyy"
                //formatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
                //before "time_region"
                dateFormatter.timeZone = TimeZone.current
              //  formatter.locale = Locale(identifier: "en_US_POSIX")
                
                let Selectedstarttime = formatter.string(from: self.startDateValue!)
                let Selectedendtime = formatter.string(from: self.endDateValue!)
                
                self.startString = "\(Selectedstarttime)"
                self.endString = "\(Selectedendtime)"
                //self.delegate?.TimeTapped(startdate: self.startDate.text ?? "", enddate: self.endDate.text ?? "")
                
                print("self.startString:\(self.startString) self.endString:\(self.endString)")
                startshowTimePicker()
                endshowTimePicker()
            }else{
                self.view.makeToast("Please select the date")
            }
            
        }
        else {
            if self.selectedStartDate != nil && self.selectedEndDate != nil {
                if isFormBooking == 1 {
                    self.saveButton.isHidden = false
                    self.saveButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "save")
                }
//                else if isFormBooking == 2 {
//                    self.saveButton.isHidden = false
//                    self.saveButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "apply_filter")
//                }
            }
        }
    }
    func hourlyAvailableTime() {
        if let hourval = self.detailsModel?.result.hoursAvailabletime {
            var hourlyValue = hourval
            if let bookedTime = self.detailsModel?.result.bookedDates {
                for book in bookedTime {
//                    if book.hoursAvailabletime.count > 0 {
//                        let bookingStart = Date(timeIntervalSince1970: Double(book.startdate))
//                        if self.selectedStartDate == bookingStart {
//                            hourlyValue = book.hoursAvailabletime
//                            self.hourArr.removeAll()
//                            break
//                        }
//                    }
//                    else {
                        let bookingStart = Date(timeIntervalSince1970: Double(book.startdate))
                        if self.selectedStartDate == bookingStart {
                            hourlyValue = [HoursAvailabletime]()
                        }
//                    }
                }
            }
            self.hourArr.removeAll()
            let dateFormatter = DateFormatter()
            //dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
            //before "time_region"
            dateFormatter.timeZone = TimeZone.current
            dateFormatter.dateFormat = "YYYY-MM-dd"
            
            let currentDate = dateFormatter.string(from: Date())
            for hours in hourlyValue {
                if dateFormatter.string(from: (self.selectedStartDate ?? Date())) == currentDate {
                    let time = hours.time.components(separatedBy: "-")

                    let currentDate = Date()
                    let timezoneOffset =  TimeZone.current.secondsFromGMT()
                    let epochDate = currentDate.timeIntervalSince1970
                    let timezoneEpochOffset = (epochDate + Double(timezoneOffset))
                    let timeZoneOffsetDate = Date(timeIntervalSince1970: timezoneEpochOffset)
                    let year = calendar.component(.year, from: timeZoneOffsetDate)
                    let month = calendar.component(.month, from: timeZoneOffsetDate)
                    let day = calendar.component(.day, from: timeZoneOffsetDate)
                    
                    let dateAsString = time.first ?? "00:00 AM"
                    let dateFormatter = DateFormatter()
                    dateFormatter.dateFormat = "h:mm a"
                    //dateFormatter.locale = Locale(identifier: "en_US_POSIX") // fixes nil if device time in 24 hour format
                    let date11 = dateFormatter.date(from: dateAsString)

                    dateFormatter.dateFormat = "HH:mm"
                    let date24 = dateFormatter.string(from: date11!)
                    
                    let timearray1 = date24.components(separatedBy: ":")
                    let dateComp = DateComponents(year: year, month: month, day: day, hour: Int(timearray1.first ?? ""), minute: Int(timearray1.last ?? ""))
                    let startDate = calendar.date(from: dateComp)
                    
                    let diffInHours = calendar.dateComponents([.minute], from: timeZoneOffsetDate, to: startDate ?? Date()).minute
                    print("diffInHours:: \(diffInHours ?? 0)")
                    if (diffInHours ?? 0) > 60 {
                        self.hourArr.append(hours)
                    }
                }
                else {
                    self.hourArr.append(hours)
                }
            }
        }
    }
    func updateMinMaxDate() {
        var section = startDateIndexPath!.section
        var item = startDateIndexPath!.item
        var minCount = 0
        var indexPathArr = [IndexPath]()
        while section < months.count && (minCount <= (self.detailsModel?.result.minimumStay ?? 0)){
            let curIndexPath = IndexPath(item: item, section: section)
            if let cell = collectionView?.cellForItem(at: curIndexPath) as? DateCollectionViewCell {
                if curIndexPath != startDateIndexPath && cell.type.contains(.Date) {
                    cell.type.insert(.DisableDate)
                    cell.configureCell()
                }
                indexPathArr.append(curIndexPath)
            }
            
            if item >= (collectionView!.numberOfItems(inSection: section) - 1) {
                // more than num of days in the month
                section += 1
                item = 0
            } else {
                minCount += 1
                item += 1
            }
        }
        print("log of 6")
        self.collectionView.reloadData()
    }
    func updateStartAndEndDate(isStartDate: Bool, date: Date?) {
        if let selectedDate = date {
            let day = calendar.component(.weekday, from: selectedDate)
            let date = calendar.component(.day, from: selectedDate)
            let month = calendar.component(.month, from: selectedDate)
            if isStartDate{
                self.startDateButton.setTitle("\(dateFormatter.shortWeekdaySymbols[day - 1])\n\(dateFormatter.shortMonthSymbols[month - 1]) \(date)", for: .normal)
            }
            else {
                self.endDateButton.setTitle("\(dateFormatter.shortWeekdaySymbols[day - 1])\n \(dateFormatter.shortMonthSymbols[month - 1]) \(date)", for: .normal)
            }
        }
    }
    
    func selectInBetweenCells(){
        var section = startDateIndexPath!.section
        var item = startDateIndexPath!.item
        var status = "false"
        var indexPathArr = [IndexPath]()
        while section < months.count, section <= endDateIndexPath!.section {
            let curIndexPath = IndexPath(item: item, section: section)
            
            if let cell = collectionView?.cellForItem(at: curIndexPath) as? DateCollectionViewCell {
                print("come here of cell:\(curIndexPath) \(startDateIndexPath) \(endDateIndexPath)")
                if curIndexPath != startDateIndexPath && curIndexPath != endDateIndexPath && cell.type.contains(.Date) {
                    if cell.type.contains(.DisableDate) || cell.type.contains(.AvailableDate) {
                        print("come here of third")
                        status = "true"
                    }else {
                        print("come here of four")
                        print("not contains blocked date:")
                        status = "false"
                        cell.type.insert(.InBetweenDate)
                        cell.configureCell()
                    }
                }else {
                    if cell.type.contains(.DisableDate) || cell.type.contains(.AvailableDate) {
                        print("come here of five")
                        status = "true"
                    }else {
                        print("come here of six")
                        status = "false"
                    }
                }
                indexPathArr.append(curIndexPath)
            }
            
            if status == "true" {
                break
            }
            
            if section == endDateIndexPath!.section && item >= endDateIndexPath!.item {
                // stop iterating beyond end date
                break
            } else if item >= (collectionView!.numberOfItems(inSection: section) - 1) {
                // more than num of days in the month
                section += 1
                item = 0
            } else {
                item += 1
            }
        }
        
        print("come here of status:\(status)")
        if status != "true" {
            // select start date to trigger cell UI change
            if let startCell = collectionView.cellForItem(at: startDateIndexPath!) as? DateCollectionViewCell {
                print("come here of 40")

                startCell.type.insert(.SelectedStartDate)
                startCell.configureCell()
            }
            // select end date to trigger cell UI change
            if let endCell = collectionView.cellForItem(at: endDateIndexPath!) as? DateCollectionViewCell {
                print("come here of 41")
                endCell.type.insert(.SelectedEndDate)
                endCell.configureCell()
            }
            collectionView.reloadData()
        }else{
            print("come here of 42")
            deselectSelectedCells()
            
            selectedStartDate = selectedEndDate
            
            startDateIndexPath = endDateIndexPath
            selectedEndDate = nil
            endDateIndexPath = nil
            if let newStartCell = collectionView.cellForItem(at: startDateIndexPath!) as? DateCollectionViewCell {
                print("come here of 43")
                newStartCell.type.insert(.Selected)
                newStartCell.configureCell()
            }
            updateStartAndEndDate(isStartDate: true, date: self.selectedStartDate)
            collectionView.reloadData()
        }
        
        //        collectionView?.performBatchUpdates({
        //        self.collectionView?.reloadItems(at: indexPathArr)
        //        }, completion: nil)
        
    }
    func deselectSelectedCells() {
        if let start = startDateIndexPath {
            var section = start.section
            var item = start.item + 1
            
            if let cell = collectionView?.cellForItem(at: start) as? DateCollectionViewCell {
                cell.type.remove([.InBetweenDate, .SelectedStartDate, .SelectedEndDate, .Selected])
                cell.configureCell()
                collectionView?.deselectItem(at: start, animated: false)
            }
            
            if let end = endDateIndexPath {
                let indexPathArr = [IndexPath]()
                while section < months.count, section <= end.section {
                    let curIndexPath = IndexPath(item: item, section: section)
                    if let cell = collectionView?.cellForItem(at: curIndexPath) as? DateCollectionViewCell {
                        cell.type.remove([.InBetweenDate, .SelectedStartDate, .SelectedEndDate, .Selected])
                        cell.configureCell()
                        collectionView?.deselectItem(at: curIndexPath, animated: false)
                    }
                    if section == end.section && item >= end.item {
                        // stop iterating beyond end date
                        break
                    } else if item >= (collectionView!.numberOfItems(inSection: section) - 1) {
                        // more than num of days in the month
                        section += 1
                        item = 0
                    } else {
                        item += 1
                    }
                }
                print("log of 3")
                collectionView.reloadData()
            }
        }
    }
    func checkNightlyBasedForCurrentDate() -> Bool {
        let time = self.detailsModel?.result.nightAvailabletime.components(separatedBy: "-") ?? [String]()
        let currentDate = Date()
        let timezoneOffset =  TimeZone.current.secondsFromGMT()
        let epochDate = currentDate.timeIntervalSince1970
        let timezoneEpochOffset = (epochDate + Double(timezoneOffset))
        let timeZoneOffsetDate = Date(timeIntervalSince1970: timezoneEpochOffset)
        let year = calendar.component(.year, from: timeZoneOffsetDate)
        let month = calendar.component(.month, from: timeZoneOffsetDate)
        let day = calendar.component(.day, from: timeZoneOffsetDate)
        
        let dateAsString = time.first ?? "00:00 AM"
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "h:mm a"
      //  dateFormatter.locale = Locale(identifier: "en_US_POSIX") // fixes nil if device time in 24 hour format
        let date11 = dateFormatter.date(from: dateAsString)

        dateFormatter.dateFormat = "HH:mm"
        let date24 = dateFormatter.string(from: date11!)
        
        let timearray1 = date24.components(separatedBy: ":")
        let dateComp = DateComponents(year: year, month: month, day: day, hour: Int(timearray1.first ?? ""), minute: Int(timearray1.last ?? ""))
        let startDate = calendar.date(from: dateComp) ?? Date()
        if startDate < Date() {
            return false
        }
        return true
    }
    func configure(cell: DateCollectionViewCell, withIndexPath indexPath: IndexPath) {
        let dateData = days[indexPath.section]
        let month = calendar.component(.month, from: months[indexPath.section])
        let year = calendar.component(.year, from: months[indexPath.section])
        if indexPath.item < dateData.prepend || indexPath.item >= (dateData.prepend + dateData.days) {
            cell.dateLabel.text = ""
            cell.type = [.Empty]
        } else {
            let todayYear = calendar.component(.year, from: today)
            let todayMonth = calendar.component(.month, from: today)
            let todayDay = calendar.component(.day, from: today)
            let curDay = indexPath.item - dateData.prepend + 1
            let isPastDate = year == todayYear && month == todayMonth && curDay < todayDay
            print("hdjrjjs\(String(curDay))")
            
            cell.dateLabel.text = String(curDay)
            cell.dateLabel.textColor = isPastDate ? (UIColor(named: "fifth_text") ?? .white) : (UIColor(named: "primary_text") ?? .white)
            cell.type = isPastDate ? [.PastDate] : [.Date]
            if todayDay == curDay, todayMonth == month, todayYear == year  {
                cell.type.insert(.Today)
                
                // MARK: Nightly based issue fixes for today date
                if self.isFormBooking == 0 {
                    if (self.detailsModel?.result.durationType ?? "") == "pernight" {
                        if !checkNightlyBasedForCurrentDate() {
                            cell.type.remove(.Today)
                            cell.type.remove(.Date)
                            cell.type.insert(.PastDate)
                        }
                    }
                }
            }
        }
        
        print("self.select:\(self.select)")
        
        // update Start Date, End Date, Inbetween Dates & disableDate
        if self.isFormBooking != 3 {
            
            if self.isFormBooking == 0 {
                if isDisableDate(indexPath: indexPath) {
                    if self.select == true {
                        print("wwe of insert")
                        cell.type.insert(.DisableDate)
                    }else{
                        print("wwe of insert 1")
                    }
                }
                else if cell.type.contains(.DisableDate){
                    if self.select == true {
                        print("wwe of remove")
                        cell.type.remove(.DisableDate)
                    }else{
                        print("wwe of remove 1")
                    }
                }
            
                if isEditedDate(indexPath: indexPath).0 {
                    if isEditedDate(indexPath: indexPath).1 == "available"{
                        print("wwe2")
                        cell.type.insert(.AvailableDate)
                    }
                    else {
                        print("wwe3")
                        cell.type.insert(.DisableDate)
                    }
                }
            }
            if startDateIndexPath != nil && indexPath == startDateIndexPath {
                if endDateIndexPath == nil {
                    print("wwe4")
                    cell.type.insert(.Selected)
                } else {
                    print("wwe5")
                    cell.type.insert(.SelectedStartDate)
                }
            }
            if endDateIndexPath != nil {
                if indexPath == endDateIndexPath {
                    print("wwe6")
                    cell.type.insert(.SelectedEndDate)
                } else if isInBetween(indexPath: indexPath) {
                    if cell.type.contains(.Date) {
                        print("wwe7")
                        cell.type.insert(.InBetweenDate)
                    }
                }
            }
        }
        else {
           // print("we know:startDate\(self.detailsModel?.result.bookedDates[indexPath.row].startdate)")
           // print("we know:endDate\(self.detailsModel?.result.bookedDates[indexPath.row].enddate)")
            
                if isEditedDate(indexPath: indexPath).0 {
                    if isEditedDate(indexPath: indexPath).1 == "available"{
                        cell.type.insert(.AvailableDate)
                    }else {
                        cell.type.insert(.BlockedDate)
                    }
                }else {
                    cell.type.remove(.AvailableDate)
                    cell.type.remove(.BlockedDate)
                }
                if isDisableDate(indexPath: indexPath) {
                    cell.type.insert(.DisableDate)
                }else if cell.type.contains(.DisableDate){
                    cell.type.remove(.DisableDate)
                }
            
            if calenderModel.availability == "onetime"{
                let checkavailble = checkAvailableOneTime(indexPath: indexPath)
                if checkavailble{
                    //cell.type.insert(.AvailableDate)
                }else{
                    cell.type.insert(.DisableDate)
                }
            }
            
                
        }
        cell.configureCell()
    }
    
    func isEditedDate(indexPath: IndexPath) -> (Bool, String) {
        let selectedMonth = months[indexPath.section]
        let dateData = days[indexPath.section]
        
        let year = calendar.component(.year, from: selectedMonth)
        let month = calendar.component(.month, from: selectedMonth)
        let curDay = indexPath.item - dateData.prepend + 1
        
        let dateComp = DateComponents(year: year, month: month, day: Int(curDay))
        let currentDate = calendar.date(from: dateComp)!
        if calenderModel != nil {
            for avl in calenderModel.calendar {
                let startAvlDate = Date(timeIntervalSince1970: Double(avl.startDate))
                let endAvlDate = Date(timeIntervalSince1970: Double(avl.endDate))
                if endAvlDate == startAvlDate && startAvlDate == currentDate {
                    return (true, avl.listStatus)
                }
            }
        }
        return (false, "")
    }
    
    func checkAvailableOneTime(indexPath: IndexPath)->Bool{
        let selectedMonth = months[indexPath.section]
        let dateData = days[indexPath.section]
        let year = calendar.component(.year, from: selectedMonth)
        let month = calendar.component(.month, from: selectedMonth)
        let curDay = indexPath.item - dateData.prepend + 1
        
        let dateComp = DateComponents(year: year, month: month, day: Int(curDay))
        let currentDate = calendar.date(from: dateComp)!
        guard let available = self.calenderModel.availability_days else{return false}
        let start_date = Date(timeIntervalSince1970: Double(available.start_date))
        let end_date = Date(timeIntervalSince1970: Double(available.end_date))
        print("start_date : \(start_date)")
        print("end_date : \(end_date)")
        
        if (currentDate >= start_date && currentDate <= end_date) {
            self.select = true
            return true
        }else {
            self.select = false
            return false
        }
    }
    
    func isDisableDate(indexPath: IndexPath) -> Bool {
    
        let selectedMonth = months[indexPath.section]
        let dateData = days[indexPath.section]
        
        let year = calendar.component(.year, from: selectedMonth)
        let month = calendar.component(.month, from: selectedMonth)
        let curDay = indexPath.item - dateData.prepend + 1
        
        let dateComp = DateComponents(year: year, month: month, day: Int(curDay))
        let currentDate = calendar.date(from: dateComp)!
        if self.isFormBooking == 3 {
            if self.calenderModel != nil {
                for avl in self.calenderModel.bookedDates {
                    let startAvlDate = Date(timeIntervalSince1970: Double(avl.startDate))
                    let endAvlDate = Date(timeIntervalSince1970: Double(avl.endDate))
                    print("startAvlDate123 \(startAvlDate)")
                    print("endAvlDate123 \(endAvlDate)")
                    print("currentDate123 \(currentDate)")
                    /*
                    //old checking date & time for comparision
                    if (currentDate >= startAvlDate && currentDate <= endAvlDate) {
                        return true
                    }
                    */
                    //only date comparsion
                    
                    if avl.fully_booked_status == "true"{
                        if (currentDate.onlyDate! >= startAvlDate.onlyDate! && currentDate.onlyDate! <= endAvlDate.onlyDate!){
                            return true
                        }
                    }else{
                        if (currentDate.onlyDate! >= startAvlDate.onlyDate! && currentDate.onlyDate! <= endAvlDate.onlyDate!){
                            return false
                        }
                    }
                }
            }
        }
        else {
            if let start = self.selectedStartDate {
                if currentDate > start {
                    let diffInDays = Utility.calendar.dateComponents([.day], from: start, to: currentDate).day
                    print("diffInDays \(diffInDays ?? 0)")
                    if (diffInDays ?? 0) < (self.detailsModel?.result.minimumStay ?? 0) || (diffInDays ?? 0) > (self.detailsModel?.result.maximumStay ?? 0) {
                        print("omega1")
                        /*
                        //old
//                        if (self.detailsModel?.result.durationType ?? "") == "pernight" {
                            return true
//                        }
                        */
                        
                        print("unique availability count:\(self.detailsModel?.result.availability.count)")
                        if let availability = self.detailsModel?.result.availability, availability.count > 0 {
                            for avl in availability {
                                let startAvlDate = Date(timeIntervalSince1970: Double(avl.startdate))
                                let endAvlDate = Date(timeIntervalSince1970: Double(avl.enddate))
                                
                                print("unique startAvlDate_cell \(startAvlDate)")
                                print("unique endAvlDate_cell \(endAvlDate)")
                                print("unique currentDate_cell \(currentDate)")

                                if (currentDate < startAvlDate || currentDate > endAvlDate) {
                                    print("omega2")
                                    self.select = true
                                    print("unique self.select \(self.select)")
                                    return true
                                }else {
                                    print("omega3")
                                    self.select = false
                                    print("unique self.select1 \(self.select)")
                                }
                            }
                        }
                    }
                }
            }
            
            print("unique availability count:\(self.detailsModel?.result.availability.count)")
            if let availability = self.detailsModel?.result.availability, availability.count > 0 {
                
                for avl in availability {
                    let startAvlDate = Date(timeIntervalSince1970: Double(avl.startdate))
                    let endAvlDate = Date(timeIntervalSince1970: Double(avl.enddate))
                    print("unique startAvlDate \(startAvlDate)")
                    print("unique endAvlDate \(endAvlDate)")
                    print("unique currentDate \(currentDate)")
                    if (currentDate < startAvlDate || currentDate > endAvlDate) {
                        print("omega2")
                        self.select = true
                        print("unique self.select \(self.select)")
                        return true
                    }else {
                        print("omega3")
                        self.select = false
                        print("unique self.select1 \(self.select)")
                    }
                }
            }
            
            if self.calenderModel != nil {
                for avl in self.calenderModel.calendar {
                    let startAvlDate = Date(timeIntervalSince1970: Double(avl.startDate))
                    let endAvlDate = Date(timeIntervalSince1970: Double(avl.endDate))
                    if endAvlDate == startAvlDate && startAvlDate == currentDate {
                        print("omega4")
                        return (avl.listStatus ?? "available")  == "available" ? false : true
                    }
                }
            }
            
            /*
            //new need to do
            if let bookingDates = self.detailsModel?.result.bookedDates, bookingDates.count > 0 {
                for avl in bookingDates {
                    print("omega5")
                    let startAvlDate = Date(timeIntervalSince1970: Double(avl.startdate))
                    let endAvlDate = Date(timeIntervalSince1970: Double(avl.enddate))
                    
                    print("omega5: startAvlDate:\(startAvlDate) endAvlDate:\(endAvlDate)")
                    
                    if currentDate >= startAvlDate && currentDate < endAvlDate {
                        print("omega5: hello")
                        return true
                    }
                }
            }
            */
            
            //old
//            if (self.detailsModel?.result.durationType ?? "") == "pernight" {
            /*
                if let bookingDates = self.detailsModel?.result.bookedDates, bookingDates.count > 0 {
                    for avl in bookingDates {
                        print("omega5")
                        let startAvlDate = Date(timeIntervalSince1970: Double(avl.startdate))
                        let endAvlDate = Date(timeIntervalSince1970: Double(avl.enddate))
                        
                        print("omega5: startAvlDate:\(startAvlDate) endAvlDate:\(endAvlDate)")
                        
                        if currentDate >= startAvlDate && currentDate < endAvlDate {
                            print("omega5: hello")
                            return true
                        }
                    }
                }
             */
//            }
            else {
             //   return self.isDisableHourlyDate(selected: currentDate)
            }
        }
        return false
    }

    func isDisableHourlyDate(selected: Date?) -> Bool {

        if let hourval = self.detailsModel?.result.hoursAvailabletime {
            var hourlyValue = hourval
            if let bookedTime = self.detailsModel?.result.bookedDates {
                for book in bookedTime {
//                    if book.hoursAvailabletime.count > 0 {
//                        let bookingStart = Date(timeIntervalSince1970: Double(book.startdate))
//                        if selected == bookingStart {
//                            hourlyValue = book.hoursAvailabletime
//                            break
//                        }
//                    }
//                    else {
                        let bookingStart = Date(timeIntervalSince1970: Double(book.startdate))
                        if selected == bookingStart {
                            hourlyValue = [HoursAvailabletime]()
                       }
//                    }
                }
            }
            self.hourArr.removeAll()
            let dateFormatter = DateFormatter()
           // dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
            //before "time_region"
            dateFormatter.timeZone = TimeZone.current
            dateFormatter.dateFormat = "YYYY-MM-dd"
            
            let currentDate = dateFormatter.string(from: Date())
            for hours in hourlyValue {
                if dateFormatter.string(from: (selected ?? Date())) == currentDate {
                    let time = hours.time.components(separatedBy: "-")
                    let currentDate = Date()
                    let timezoneOffset =  TimeZone.current.secondsFromGMT()
                    let epochDate = currentDate.timeIntervalSince1970
                    let timezoneEpochOffset = (epochDate + Double(timezoneOffset))
                    let timeZoneOffsetDate = Date(timeIntervalSince1970: timezoneEpochOffset)
                    let year = calendar.component(.year, from: timeZoneOffsetDate)
                    let month = calendar.component(.month, from: timeZoneOffsetDate)
                    let day = calendar.component(.day, from: timeZoneOffsetDate)
                    
                    let dateAsString = time.first ?? "00:00 AM"
                    let dateFormatter = DateFormatter()
                    dateFormatter.dateFormat = "h:mm a"
                  //  dateFormatter.locale = Locale(identifier: "en_US_POSIX") // fixes nil if device time in 24 hour format
                    let date11 = dateFormatter.date(from: dateAsString)

                    dateFormatter.dateFormat = "HH:mm"
                    let date24 = dateFormatter.string(from: date11!)
                    
                    let timearray1 = date24.components(separatedBy: ":")
                    let dateComp = DateComponents(year: year, month: month, day: day, hour: Int(timearray1.first ?? ""), minute: Int(timearray1.last ?? ""))
                    let startDate = calendar.date(from: dateComp)
                    
                    let diffInHours = calendar.dateComponents([.minute], from: timeZoneOffsetDate, to: startDate ?? Date()).minute
                    print("diffInHours:: \(diffInHours ?? 0)")
                    if (diffInHours ?? 0) > 60 {
                        self.hourArr.append(hours)
                    }
                }
                else {
                    self.hourArr.append(hours)
                }
            }
        }
        if self.hourArr.count > 0 {
            return false
        }
        else {
            return true
        }
    }
    func isInBetween(indexPath: IndexPath) -> Bool {
        if let start = startDateIndexPath, let end = endDateIndexPath {
            return (indexPath.section > start.section || (indexPath.section == start.section && indexPath.item > start.item))
                && (indexPath.section < end.section || (indexPath.section == end.section && indexPath.item < end.item))
        }
        return false
    }
}
extension DatePickerViewController: UIPopoverPresentationControllerDelegate {
    
}
extension DatePickerViewController: datePickerDelegate {
    
    func clearFilterData(){
        
    }
    
    func datePickerAct(_ startDate: Date, _ endDate: Date)
    {
        
    }
    func AvailableBlockAct(_ selectedDate: [CalendarBlockModel], calenderModel: CalendarResultModel) {
        
    }
    func reviewAndPayData(startDate: String, endDate: String, type: String, bookingTime: String, viewModel: ViewDetailsModel?, guestCount: Int) {
        
    }
    func filterViewData(_ filterStruct: FilterData, dateFilter: String){
    }
}

extension Date {
    var onlyDate: Date? {
        get {
            let calender = Utility.calendar
            var dateComponents = calender.dateComponents([.year, .month, .day], from: self)
            dateComponents.timeZone = NSTimeZone.system
            return calender.date(from: dateComponents)
        }
    }
}

extension DatePickerViewController {
    
    func startshowTimePicker(){
        startTimePicker.datePickerMode = .time
        if #available(iOS 13.4, *) {
            startTimePicker.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        startTimePicker.locale = NSLocale(localeIdentifier: "en_US") as Locale  //12 hour format
        //past time hide for current date and enable
        let fullDate = self.startString
        // Create Date Formatter
        let dateFormatter = DateFormatter()

        // Set Date Format
        dateFormatter.dateFormat = "MM/dd/yyyy"
      //  dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
        //before "time_region"
        dateFormatter.timeZone = TimeZone.current
      //  dateFormatter.locale = Locale(identifier: "en_US_POSIX")

        // Convert String to Date
        dateFormatter.date(from: fullDate)
        print("fulldate23\(fullDate)")
        let now = Date()
        
        let calendar = Utility.calendar
        let result = calendar.compare(now, to: dateFormatter.date(from: fullDate) ?? Date(), toGranularity: .day)
        let isSameDay = result == .orderedSame

        if isSameDay {

            print("Same Date Past Time Disabled")

            startTimePicker.minimumDate = now.addingTimeInterval(5 * 60)
            startTimePicker.date = now.addingTimeInterval(5 * 60)
            self.startshowTimePicker1()
        } else {
            
            print("Different Date Past Time Enabled")
            startTimePicker.minimumDate = nil
            startTimePicker.date = now
            
        }
        //ToolBar
        let toolbar = UIToolbar();
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(startdonetimePicker));
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace, target: nil, action: nil)
        let cancelButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(startcanceltimePicker));
        toolbar.setItems([cancelButton,spaceButton,doneButton], animated: false)
        startDate_.inputAccessoryView = toolbar
        startDate_.inputView = startTimePicker
        
    }
    
    func endshowTimePicker(){
        endTimePicker.datePickerMode = .time
        if #available(iOS 13.4, *) {
            endTimePicker.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        endTimePicker.locale = NSLocale(localeIdentifier: "en_US") as Locale  //12 hour format
//        TimePicker.locale = NSLocale(localeIdentifier: "en_GB") as Locale    //24 hour format
        
        //TimePicker.minimumDate = Date()
        
        //past time hide for current date and enable
        let fullDate = self.endString
        // Create Date Formatter
        let dateFormatter = DateFormatter()

        // Set Date Format
        dateFormatter.dateFormat = "MM/dd/yyyy"
       // dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
        //before "time_region"
        dateFormatter.timeZone = TimeZone.current
       // dateFormatter.locale = Locale(identifier: "en_US_POSIX")

        // Convert String to Date
        dateFormatter.date(from: fullDate)
        print("fulldate23\(fullDate)")
        let now = Date()
        let calendar = Utility.calendar
        let result = calendar.compare(now, to: dateFormatter.date(from: fullDate) ?? Date(), toGranularity: .day)
        let isSameDay = result == .orderedSame

        if isSameDay {

            print("Same Date Past Time Disabled")

            endTimePicker.minimumDate = now.addingTimeInterval(5 * 60)
            endTimePicker.date = now.addingTimeInterval(5 * 60)
            self.endshowTimePicker1()


        } else {
            print("Different Date Past Time Enabled")
            endTimePicker.minimumDate = nil
            endTimePicker.date = now
        }

        //ToolBar
        let toolbar = UIToolbar();
        toolbar.sizeToFit()
        let doneButton = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(enddonetimePicker));
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace, target: nil, action: nil)
        let cancelButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(endcanceltimePicker));
        toolbar.setItems([cancelButton,spaceButton,doneButton], animated: false)
        endDate_.inputAccessoryView = toolbar
        endDate_.inputView = endTimePicker
        
    }
    func startshowTimePicker1() {
            startTimePicker.datePickerMode = .time
            
            if #available(iOS 13.4, *) {
                startTimePicker.preferredDatePickerStyle = .wheels
            }
            
            startTimePicker.locale = Locale(identifier: "en_US") // 12-hour format
            startTimePicker.minuteInterval = 30 // Set minute interval to 30 minutes
            
            // Get the current time
            let now = Date()
            let calendar = Calendar.current

            // Set the current hour and minute components
            let currentComponents = calendar.dateComponents([.hour, .minute], from: now)
            let currentHour = currentComponents.hour ?? 0
            let currentMinute = currentComponents.minute ?? 0
            
            // Determine the minimum selectable time
            var minSelectableHour = currentHour
            var minSelectableMinute = 0

            if currentMinute >= 30 {
                minSelectableHour += 1 // Move to the next hour
                minSelectableMinute = 0 // Next valid minute is 00
            } else {
                minSelectableMinute = 30 // Next valid minute is 30
            }
            
            // Set the minimum date
            if let minDate = calendar.date(bySettingHour: minSelectableHour, minute: minSelectableMinute, second: 0, of: now) {
                startTimePicker.minimumDate = minDate
            }
            
            // Set the default selected date to minimum date
            startTimePicker.date = startTimePicker.minimumDate ?? now

            // ToolBar
            let toolbar = UIToolbar()
            toolbar.sizeToFit()
            let doneButton = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(startdonetimePicker))
            let spaceButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
            let cancelButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(startcanceltimePicker))
            toolbar.setItems([cancelButton, spaceButton, doneButton], animated: false)
            startDate_.inputAccessoryView = toolbar
            startDate_.inputView = startTimePicker
        }
        func endshowTimePicker1() {
            endTimePicker.datePickerMode = .time
            
            if #available(iOS 13.4, *) {
                endTimePicker.preferredDatePickerStyle = .wheels
            }
            
            endTimePicker.locale = Locale(identifier: "en_US") // 12-hour format
            endTimePicker.minuteInterval = 30 // Set minute interval to 30 minutes
            
            // Get the current time
            let now = Date()
            let calendar = Calendar.current

            // Set the current hour and minute components
            let currentComponents = calendar.dateComponents([.hour, .minute], from: now)
            let currentHour = currentComponents.hour ?? 0
            let currentMinute = currentComponents.minute ?? 0
            
            // Determine the minimum selectable time
            var minSelectableHour = currentHour
            var minSelectableMinute = 0

            if currentMinute >= 30 {
                minSelectableHour += 1 // Move to the next hour
                minSelectableMinute = 0 // Next valid minute is 00
            } else {
                minSelectableMinute = 30 // Next valid minute is 30
            }
            
            // Set the minimum date for the time picker
            if let minDate = calendar.date(bySettingHour: minSelectableHour, minute: minSelectableMinute, second: 0, of: now) {
                endTimePicker.minimumDate = minDate
            }
            
            // Set the default selected date to minimum date
            endTimePicker.date = endTimePicker.minimumDate ?? now

            // ToolBar
            let toolbar = UIToolbar()
            toolbar.sizeToFit()
            let doneButton = UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(enddonetimePicker))
            let spaceButton = UIBarButtonItem(barButtonSystemItem: .flexibleSpace, target: nil, action: nil)
            let cancelButton = UIBarButtonItem(title: "Cancel", style: .plain, target: self, action: #selector(endcanceltimePicker))
            toolbar.setItems([cancelButton, spaceButton, doneButton], animated: false)
            endDate_.inputAccessoryView = toolbar
            endDate_.inputView = endTimePicker
        }
    @objc func startdonetimePicker(){
            let txtformatter = DateFormatter()
//            txtformatter.dateFormat = "hh:mm a"    //12 hours format
            txtformatter.dateFormat = "HH:mm"        //24 hours format
            startDate.text! = txtformatter.string(from: startTimePicker.date)
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            
            let Selectedtime = formatter.string(from: startTimePicker.date)
           let SelectedDateandTimke = "\(self.startString) \(Selectedtime)"
           print("SelectDateAndTime ===>\(SelectedDateandTimke)")
           self.startDate.text = "\(SelectedDateandTimke)"
        self.startTimeDate = self.startDate.text ?? ""
        self.endTimeDate = self.endDate.text ?? ""
     //   self.delegate?.TimeTapped(startdate: self.startDate.text ?? "", enddate: self.endDate.text ?? "")
           self.view.endEditing(true)
    }
    
    @objc func startcanceltimePicker(){
        self.view.endEditing(true)
    }
    
    @objc func enddonetimePicker(){
            let txtformatter = DateFormatter()
//            txtformatter.dateFormat = "hh:mm a"    //12 hours format
            txtformatter.dateFormat = "HH:mm"        //24 hours format
            endDate.text! = txtformatter.string(from: endTimePicker.date)
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            
            let Selectedtime = formatter.string(from: endTimePicker.date)
           let SelectedDateandTimke = "\(self.endString) \(Selectedtime)"
           print("SelectDateAndTime ===>\(SelectedDateandTimke)")
           self.endDate.text = "\(SelectedDateandTimke)"
        self.startTimeDate = self.startDate.text ?? ""
        self.endTimeDate = self.endDate.text ?? ""
       // self.delegate?.TimeTapped(startdate: self.startDate.text ?? "", enddate: self.endDate.text ?? "")
           self.view.endEditing(true)
    }
    
    @objc func endcanceltimePicker(){
        self.view.endEditing(true)
    }
    
    func checkStatus(diff2: Double) {
        Utility().startAnimation(viewController: self)
        self.viewModel.checkStatus(user_id: (UserDefaultModule().getCurrentUserID() as String? ?? ""), list_id: "\(self.detailsModel?.result.listId ?? 0)", type: self.type, start_date: self.startTimeDate, end_date: self.endTimeDate, onSuccess: { (success) in
            
            if self.viewModel.checkStatus?.type == "allow"{
                let currentDate = Date()
                let dateFormatter = DateFormatter()
                dateFormatter.timeZone = TimeZone.current
                dateFormatter.locale = Locale(identifier: "UTC") // set locale to reliable US_POSIX
                dateFormatter.dateFormat = "MM/dd/yyyy HH:mm"
                let date2 = dateFormatter.string(from:currentDate)
                print("date2: \(date2)")
                print("sucesss")
                Utility().stopAnimation(viewController: self)
                self.guestData(startDate: self.startTimeDate, endDate: self.endTimeDate, type: self.type, bookingTime: "\(diff2)", viewModel: self.detailsModel, guestCount: self.guestcount)
            }else{
                Utility().stopAnimation(viewController: self)
                let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "already_have_book2") as? String ?? "Already have a booking on selected time range. Please message the lender for the availability of the listing.", preferredStyle: .alert)
                let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in

                }
                alert.addAction(action)
                self.present(alert, animated: true, completion: nil)
            }
        }, onFailure: { (failure) in
            Utility().stopAnimation(viewController: self)
        })
    }
    
    @IBAction func chooseBtnAct(_ sender: Any){
        if self.startTimeDate != "" && self.endTimeDate != "" && self.selectedStartDate != nil{
            let isoDate = self.startTimeDate
            let isoDate1 = self.endTimeDate
            
            print("self.startTimeDate:\(self.startTimeDate) self.endTimeDate:\(self.endTimeDate)")
            
            let dateFormatter = DateFormatter()
           // dateFormatter.locale = Locale(identifier: "en_US_POSIX")
            dateFormatter.dateFormat = "MM/dd/yyyy HH:mm"
            let date = dateFormatter.date(from:isoDate)!
            let date1 = dateFormatter.date(from:isoDate1)!
            let diff = calendar.dateComponents([.hour], from: date, to: date1).hour
            let diff1 = calendar.dateComponents([.minute], from: date, to: date1).minute
            
            let diff2 : Double = Double((Double(diff1 ?? 0))/60)
            
            print("difference in time: \(diff ?? 0) \(diff1 ?? 0) \(diff2 ?? 0.0) \(self.minimum_hours)")
            if self.minimum_hours != 0 && self.minimum_hours != 0.0{
                if self.minimum_hours <= diff2 {
                    if !UserDefaultModule.shared.getEmailVerifyStatus() {
                        let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "please_verify_email") as? String ?? "Please verify your email ID before booking", preferredStyle: .alert)
                        let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                           // self.delegate?.datePickerAct()
                            self.navigationController?.popViewController(animated: true)
                            let pageObj = ProfilePage()
                            self.navigationController?.pushViewController(pageObj, animated: true)
                        }
                        alert.addAction(action)
                        self.present(alert, animated: true, completion: nil)
                        
                    }else if !UserDefaultModule.shared.getphoneVerifyStatus() {
                        
                        let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "please verify your phone number") as? String ?? "To be able to borrow an item, please provide profile information such as phone number and residence address.", preferredStyle: .alert)
                        let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                           // self.delegate?.datePickerAct()
                            self.navigationController?.popViewController(animated: true)
                            let pageObj = ProfilePage()
                            self.navigationController?.pushViewController(pageObj, animated: true)
                            
                        }
                        alert.addAction(action)
                        self.present(alert, animated: true, completion: nil)
                    }else if !UserDefaultModule.shared.getaddressVerifyStatus() {
                        
                        let alert = UIAlertController(title: "", message: "please add your Residence Address", preferredStyle: .alert)
                        let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                           //self.delegate?.datePickerAct()
                            self.navigationController?.popViewController(animated: true)
                            let pageObj = ProfilePage()
                            self.navigationController?.pushViewController(pageObj, animated: true)
                        }
                        alert.addAction(action)
                        self.present(alert, animated: true, completion: nil)
                    }else {
                        self.checkStatus(diff2:diff2)
                        /*
                        let currentDate = Date()
                        let dateFormatter = DateFormatter()
                       // dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
                        //before "time_region"
                        dateFormatter.timeZone = TimeZone.current
                        dateFormatter.locale = Locale(identifier: "UTC") // set locale to reliable US_POSIX
                        dateFormatter.dateFormat = "MM/dd/yyyy HH:mm"
                        let date2 = dateFormatter.string(from:currentDate)
                        print("date2: \(date2)")
                        print("sucesss")
                        self.guestData(startDate: self.startTimeDate, endDate: self.endTimeDate, type: type, bookingTime: "\(diff2)", viewModel: self.detailsModel, guestCount: self.guestcount)
                        */
                    }
                }else {
                    let minimumHour = self.minimum_hours.removeZerosFromEnd()
                    self.view.makeToast("Minimum rental period is \(minimumHour == "1" ? "\(minimumHour) hour" : "\(minimumHour) hours")")
//                    self.view.makeToast("kindly select minimum \(self.minimum_hours.removeZerosFromEnd()) hours")
                }
            }else {
//                if !UserDefaultModule.shared.getEmailVerifyStatus() {
//
//                    let alert = UIAlertController(title: "Login", message: Utility().language().value(forKey: "please_verify_email") as? String ?? "Please verify your email ID before booking", preferredStyle: .alert)
//                    let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
//                        self.dismiss(animated: true, completion: nil)
//                        self.delegate?.datePickerAct()
//                    }
//                    alert.addAction(action)
//                    self.present(alert, animated: true, completion: nil)
//
//                }else if !UserDefaultModule.shared.getphoneVerifyStatus() {
//                    let alert = UIAlertController(title: "Login", message: "please verify your phone number", preferredStyle: .alert)
//                    let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
//                        self.dismiss(animated: true, completion: nil)
//                        self.delegate?.datePickerAct()
//
//                    }
//                    alert.addAction(action)
//                    self.present(alert, animated: true, completion: nil)
//                }else if !UserDefaultModule.shared.getaddressVerifyStatus() {
//
//                    let alert = UIAlertController(title: "Login", message: "please add your Residence Address", preferredStyle: .alert)
//                    let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
//                        self.dismiss(animated: true, completion: nil)
//                        self.delegate?.datePickerAct()
//
//                    }
//                    alert.addAction(action)
//                    self.present(alert, animated: true, completion: nil)
//                }else {
                    
                    let currentDate = Date()
                    let dateFormatter = DateFormatter()
                   // dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
                //before "time_region"
                dateFormatter.timeZone = TimeZone.current
                    dateFormatter.locale = Locale(identifier: "UTC") // set locale to reliable US_POSIX
                    dateFormatter.dateFormat = "MM/dd/yyyy HH:mm"
                    let date2 = dateFormatter.string(from:currentDate)
                    print("date2: \(date2)")
                    print("sucesss")
                    self.guestData(startDate: self.startTimeDate, endDate: self.endTimeDate, type: type, bookingTime: "\(diff2)", viewModel: self.detailsModel, guestCount: self.guestcount)
                    self.navigationController?.popViewController(animated: true)
//                }
            }
        }else {
            print("self.selectedStartDate_updateSelected1:\(self.selectedStartDate)")
            self.view.makeToast("Please select start and end time")
        }
    }
}


extension DatePickerViewController : UITextFieldDelegate{
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        print("self.selectedStartDate1:\(String(describing: self.selectedStartDate))")
        if textField == self.startDate || textField == self.endDate || textField == self.startDate_  || textField == self.endDate_{
            if self.selectedStartDate != nil {
                startshowTimePicker()
                endshowTimePicker()
                return true
            }else{
                self.view.makeToast("Please select the date")
                return false
            }
        }
        return true
    }
}
