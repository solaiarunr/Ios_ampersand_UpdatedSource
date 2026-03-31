//
//  ChooseBookingTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 02/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import DropDown

protocol TimeandDateDelegate {
    func TimeTapped(startdate: String, enddate: String)
}

class ChooseBookingTableViewCell: UITableViewCell {
    
    @IBOutlet weak var dividerView: UIView!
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
    @IBOutlet weak var minimumRental: UILabel!
    
    @IBOutlet weak var stack: UIStackView!
    
    var startString = ""
    var endString = ""
    var delegate: TimeandDateDelegate?
    
    let startTimePicker = UIDatePicker()
    let endTimePicker = UIDatePicker()
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.stack.setCustomSpacing(3, after: self.titleLabel)
        self.stack.setCustomSpacing(10, after: self.dateLabel)
        
        self.chooseButton.cornerMiniumRadius()
        self.startDateView.darkElevationEffect()
        self.endDateView.darkElevationEffect()
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular17, align: .left, text: "")
        self.startTimeLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "start_time")
        self.EndTimeLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "end_time")
        self.dateLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular14, align: .left, text: "")
        self.minimumRental.config(color: UIColor(named: "third_text") ?? .white, font: regular14, align: .left, text: "minimum_rental_apply")
//        self.startDate.config(color: UIColor(named: "TitleColor") ?? .white, font: fontsemi16, align: .left, text: "")
//        self.endDate.config(color: UIColor(named: "primary_text") ?? .white, font: fontsemi16, align: .left, text: "")
        self.chooseButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "choose")
        self.chooseButton.backgroundColor = UIColor(named: "AppColor") ?? .white
        self.dateLabel.isHidden = true
        self.minimumRental.isHidden = true
    }
    func loadData(text: String, type: String, start_date: Date, end_date: Date) {
        let dateForm = DateFormatter()
        let formatter = DateFormatter()
        formatter.dateFormat = "MM/dd/yyyy"
        //formatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
        //before "time_region"
        formatter.timeZone = TimeZone.current
       // formatter.locale = Locale(identifier: "en_US_POSIX")
        
        let Selectedstarttime = formatter.string(from: start_date)
        let Selectedendtime = formatter.string(from: end_date)

        self.startString = "\(Selectedstarttime)"

        self.endString = "\(Selectedendtime)"
        self.delegate?.TimeTapped(startdate: self.startDate.text ?? "", enddate: self.endDate.text ?? "")
        startshowTimePicker()
        endshowTimePicker()
    }
    
    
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
        //dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
        //before "time_region"
        dateFormatter.timeZone = TimeZone.current
       // dateFormatter.locale = Locale(identifier: "en_US_POSIX")

        // Convert String to Date
        dateFormatter.date(from: fullDate)
        print("fulldate23\(fullDate)")
        let now = Date()
        
       // let calendar = Calendar.current
        let calendar = Utility.calendar
        let result = calendar.compare(now, to: dateFormatter.date(from: fullDate) ?? Date(), toGranularity: .day)
        let isSameDay = result == .orderedSame

        if isSameDay {

            print("Same Date Past Time Disabled")

            startTimePicker.minimumDate = now.addingTimeInterval(5 * 60)
            startTimePicker.date = now.addingTimeInterval(5 * 60)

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
        startDate.inputAccessoryView = toolbar
        startDate.inputView = startTimePicker
        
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
      //  dateFormatter.locale = Locale(identifier: "en_US_POSIX")

        // Convert String to Date
        dateFormatter.date(from: fullDate)
        print("fulldate23\(fullDate)")
        let now = Date()
        //let calendar = Calendar.current
        let calendar = Utility.calendar
        let result = calendar.compare(now, to: dateFormatter.date(from: fullDate) ?? Date(), toGranularity: .day)
        let isSameDay = result == .orderedSame

        if isSameDay {

            print("Same Date Past Time Disabled")

            endTimePicker.minimumDate = now.addingTimeInterval(5 * 60)
            endTimePicker.date = now.addingTimeInterval(5 * 60)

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
        endDate.inputAccessoryView = toolbar
        endDate.inputView = endTimePicker
    }
    
    @objc func startdonetimePicker(){
        let txtformatter = DateFormatter()
//      txtformatter.dateFormat = "hh:mm a"    //12 hours format
            txtformatter.dateFormat = "HH:mm"        //24 hours format
            startDate.text! = txtformatter.string(from: startTimePicker.date)
            let formatter = DateFormatter()
            formatter.dateFormat = "HH:mm"
            
            let Selectedtime = formatter.string(from: startTimePicker.date)
           let SelectedDateandTimke = "\(self.startString) \(Selectedtime)"
           print("SelectDateAndTime ===>\(SelectedDateandTimke)")
           self.startDate.text = "\(SelectedDateandTimke)"
        self.delegate?.TimeTapped(startdate: self.startDate.text ?? "", enddate: self.endDate.text ?? "")
           self.contentView.endEditing(true)
    }
    
    @objc func startcanceltimePicker(){
        self.contentView.endEditing(true)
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
        self.delegate?.TimeTapped(startdate: self.startDate.text ?? "", enddate: self.endDate.text ?? "")
           self.contentView.endEditing(true)
    }
    
    @objc func endcanceltimePicker(){
        self.contentView.endEditing(true)
    }
    func loadReviewAndPayData(result: PayResult, index: Int) {
        let appDelegate = UIApplication.shared.delegate as! AppDelegate
        self.titleLabel.isHidden = false
        self.calenderView.isHidden = true
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular17, align: .left, text: "price_text")
        //self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "check_price_details")
        self.dateLabel.isHidden = false
        //minimum Rental Price
      //  self.minimumRental.isHidden = false
        self.chooseButton.backgroundColor = UIColor(named: "White") ?? .white
        self.chooseButton.config(color: UIColor(named: "AppColor") ?? .white, font: regularFont, align: .trailing, title: "choose")

        if index == 6 {
            self.dateLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular14, align: .left, text: "check_price_details")
            let currency = appDelegate.isGuest ? (result.currency ?? "") : (result.listCurrency ?? "")
            var desc = ""
            if result.hostId != "\((UserDefaultModule().getCurrentUserID() ?? ""))" {
               // desc = String(format: "%.2f", Double(result.grandTotal ?? "0") ?? 0)
                let minimum_rental_price_applied = result.minimum_rental_price_applied ?? ""
                minimumRental.isHidden = minimum_rental_price_applied == "true" ? false : true
                desc = (Double(result.grandTotal) ?? 0.0).removeZerosFromEnd(min: 2)
            }else {
                let commissionfee = Double(result.commissionFee ?? 0)
                let stayfee = Double(result.stayFee ?? 0)
                let securityfee = Double(result.securityDeposit ?? 0)
                let total = (stayfee - commissionfee) + securityfee
                print("stayfee : \(stayfee) | commissionfee : \(commissionfee) | securityfee : \(securityfee)")
                print("total fees: \(total)")
                //desc = String(format: "%.2f", Double(total))
                desc = Double(total).removeZerosFromEnd(min: 2)
            }
            let minimum_rental_price_applied = result.minimum_rental_price_applied ?? ""
            minimumRental.isHidden = minimum_rental_price_applied == "true" ? false : true
            self.chooseButton.setTitle("\(currency) \(desc)", for: .normal)
        }
        else {
            
           
        }
    }
}
