import UIKit
import DropDown

protocol redirectdelegate {
    func datePickerAct()
    
    
}

class GuestCalenderViewController: UIViewController, TimeandDateDelegate {
    
    @IBOutlet weak var tableViewHeightConst: NSLayoutConstraint!
    @IBOutlet weak var tableView: UITableView!
    var detailsModel: ViewDetailsModel?
    var delegate :redirectdelegate?
    var startDate: Date?
    var endDate: Date?
    var startTimeDate = ""
    var endTimeDate = ""
    var minimum_hours = 0.0
    var calendar: Calendar {
        return Utility.calendar
    }
    let dateFormatter = DateFormatter()
    var calenderVC: DatePickerViewController?
    var guestcount = 1
    var hourArr = [HoursAvailabletime]()
    var type = ""
    let dropDown = DropDown()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.configUI()
        // Do any additional setup after loading the view.
    }
    override func viewDidAppear(_ animated: Bool) {
        self.tableView.reloadData()
    }
    func configUI() {
        self.tableView.register(UINib(nibName: "GuestTableViewCell", bundle: nil), forCellReuseIdentifier: "GuestTableViewCell")
        self.tableView.register(UINib(nibName: "ChooseBookingTableViewCell", bundle: nil), forCellReuseIdentifier: "ChooseBookingTableViewCell")
        self.view.isUserInteractionEnabled = true
        let gesture = UITapGestureRecognizer(target: self, action: #selector(self.viewGuestureAct(_:)))
        gesture.delegate = self
        self.view.addGestureRecognizer(gesture)
        if let hourval = self.detailsModel?.result.hoursAvailabletime {
            var hourlyValue = hourval
            if let bookedTime = self.detailsModel?.result.bookedDates {
                for book in bookedTime {
                    if book.hoursAvailabletime.count > 0 {
                        let bookingStart = Date(timeIntervalSince1970: Double(book.startdate))
                        if self.startDate == bookingStart {
                            hourlyValue = book.hoursAvailabletime
                            break
                        }
                        else {
                            if self.startDate == bookingStart {
                                hourlyValue = [HoursAvailabletime]()
                            }
                        }
                    }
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
                if dateFormatter.string(from: (startDate ?? Date())) == currentDate {
                    let time = hours.time.components(separatedBy: "-")
                    let dateFormatterGet = DateFormatter()
                   // dateFormatterGet.timeZone = TimeZone(abbreviation: "GMT+0:00")
                    //before "time_region"
                    dateFormatter.timeZone = TimeZone.current
                  //  dateFormatterGet.locale = Locale(identifier: "en_US_POSIX")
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
                    //dateFormatter.locale = Locale(identifier: "en_US_POSIX") // fixes nil if device time in 24 hour format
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

    }
    @objc func viewGuestureAct(_ gesture: UITapGestureRecognizer) {
        calenderVC?.guestDismissViewAct()
        self.dismiss(animated: true, completion: nil)
    }
    override func viewDidDisappear(_ animated: Bool) {
        self.tableView.reloadData()
    }
}
extension GuestCalenderViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
//        if self.detailsModel?.result.durationType == "pernight" {
            return 1
//        }
//        else {
//            return 2 + self.hourArr.count
//        }
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
//        if indexPath.row == 0 {
//            return UITableView.automaticDimension
//        }
//        else if indexPath.row == 1 && (self.detailsModel?.result.durationType ?? "") == "perhour" {
//            return 50
//        }
//        else {
            return 140
//        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
//        if indexPath.row == 0 {
//            let cell = tableView.dequeueReusableCell(withIdentifier: "GuestTableViewCell") as! GuestTableViewCell
//            cell.bookingViewAct()
//            DispatchQueue.main.async {
//                self.tableViewHeightConst.constant = 250
//                if self.tableView.contentSize.height < 250 {
//                    self.tableViewHeightConst.constant = tableView.contentSize.height
//                }
//
//            }
//            cell.dividerView.isHidden = true
//
//            return cell
//        }
//        else if indexPath.row == 1 && (self.detailsModel?.result.durationType ?? "") == "perhour" {
//            let cell = tableView.dequeueReusableCell(withIdentifier: "ChooseBookingTableViewCell") as! ChooseBookingTableViewCell
//            cell.dividerView.isHidden = true
//            cell.chooseButton.isHidden = true
//            if let start = startDate {
//                let day = calendar.component(.weekday, from: start)
//                let date = calendar.component(.day, from: start)
//                let month = calendar.component(.month, from: start)
//                cell.titleLabel.text = "\(dateFormatter.shortWeekdaySymbols[day - 1]) \(dateFormatter.shortMonthSymbols[month - 1]) \(date)"
//            }
//            return cell
//        }
//        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ChooseBookingTableViewCell") as! ChooseBookingTableViewCell
            cell.dividerView.isHidden = true
            cell.chooseButton.isHidden = false
            cell.delegate = self
//            if (self.detailsModel?.result.durationType ?? "") == "pernight" {
//                if let start = self.startDate, let end = self.endDate {
                    
//                    let dateForm = DateFormatter()
//
//                    let date = calendar.component(.day, from: start)
//                    let month = calendar.component(.month, from: start)
//                    let end_date = calendar.component(.day, from: end)
//                    let end_month = calendar.component(.month, from: end)
                    
                    
//                    dateForm.dateFormat = "MM-dd-YYYY"
//                    print(dateForm.string(from: start))
//                    print(dateForm.string(from: end))
//                    let diffInDays = Calendar.current.dateComponents([.day], from: start, to: end).day

                    cell.loadData(text: "", type: (self.detailsModel?.result.durationType ?? ""), start_date: self.startDate ?? Date(),end_date: self.endDate ?? Date())
//                }
                cell.chooseButton.tag = indexPath.row
                cell.chooseButton.addTarget(self, action: #selector(self.chooseButtonAct(_:)), for: .touchUpInside)
        
//            }
//            else {
//                cell.loadData(text: self.hourArr[indexPath.row - 2].time, type: (self.detailsModel?.result.durationType ?? ""), date: "")
//            }
            cell.chooseButton.tag = indexPath.row
            cell.chooseButton.addTarget(self, action: #selector(self.chooseButtonAct(_:)), for: .touchUpInside)
            DispatchQueue.main.async {
                self.tableViewHeightConst.constant = 250
                if self.tableView.contentSize.height < 250 {
                    self.tableViewHeightConst.constant = tableView.contentSize.height
                }
                
            }
            return cell
//        }
    }
    
    func TimeTapped(startdate: String, enddate: String) {
        self.startTimeDate = startdate
        self.endTimeDate = enddate
    }
        
    @objc func chooseButtonAct(_ sender: UIButton) {
    
        if self.startTimeDate != "" && self.endTimeDate != "" {
            let isoDate = self.startTimeDate
            let isoDate1 = self.endTimeDate
            let dateFormatter = DateFormatter()
           // dateFormatter.locale = Locale(identifier: "en_US_POSIX")
            dateFormatter.dateFormat = "MM/dd/yyyy HH:mm"
            let date = dateFormatter.date(from:isoDate)!
            let date1 = dateFormatter.date(from:isoDate1)!
            let diff = calendar.dateComponents([.hour], from: date, to: date1).hour
            
            let diff1 = calendar.dateComponents([.minute], from: date, to: date1).minute
            
            let diff2 : Double = Double((Double(diff1 ?? 0))/60)
            
            print("difference in time: \(diff ?? 0) \(diff1 ?? 0) \(diff2 ?? 0.0)")
            print("self.minimum_hours:\(self.minimum_hours)")
            if self.minimum_hours != 0 && self.minimum_hours != 0.0 {
                if self.minimum_hours <= diff2 {
                    if !UserDefaultModule.shared.getEmailVerifyStatus() {
                       
                        let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "please_verify_email") as? String ?? "Please verify your email ID before booking", preferredStyle: .alert)
                        let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                            self.dismiss(animated: true, completion: nil)
                            self.delegate?.datePickerAct()
                        }
                        alert.addAction(action)
                        self.present(alert, animated: true, completion: nil)
                        
                    }else if !UserDefaultModule.shared.getphoneVerifyStatus() {
                        
                        let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "please verify your phone number") as? String ?? "To be able to borrow an item, please provide profile information such as phone number and residence address.", preferredStyle: .alert)
                        let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                            self.dismiss(animated: true, completion: nil)
                            self.delegate?.datePickerAct()
                            
                        }
                        alert.addAction(action)
                        self.present(alert, animated: true, completion: nil)
                    }else if !UserDefaultModule.shared.getaddressVerifyStatus() {
                        
                        let alert = UIAlertController(title: "", message: "please add your Residence Address", preferredStyle: .alert)
                        let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                            self.dismiss(animated: true, completion: nil)
                            self.delegate?.datePickerAct()
                        }
                        alert.addAction(action)
                        self.present(alert, animated: true, completion: nil)
                    }else {
                        
                        let currentDate = Date()
                        let dateFormatter = DateFormatter()
                        //dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
                        //before "time_region"
                        dateFormatter.timeZone = TimeZone.current
                        dateFormatter.locale = Locale(identifier: "UTC") // set locale to reliable US_POSIX
                        dateFormatter.dateFormat = "MM/dd/yyyy HH:mm"
                        let date2 = dateFormatter.string(from:currentDate)
                        print("date2: \(date2)")
                        print("sucesss")
                        calenderVC?.guestData(startDate: self.startTimeDate, endDate: self.endTimeDate, type: type, bookingTime: "\(diff2)", viewModel: self.detailsModel, guestCount: self.guestcount)
                        self.dismiss(animated: true, completion: nil)
                    }
                }else {
//                    self.view.makeToast("kindly select minimum \(self.minimum_hours) hours")
                    self.view.makeToast("Minimum rental period is \(self.minimum_hours.removeZerosFromEnd()) hours")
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
                calenderVC?.guestData(startDate: self.startTimeDate, endDate: self.endTimeDate, type: type, bookingTime: "\(diff2)", viewModel: self.detailsModel, guestCount: self.guestcount)
                    self.dismiss(animated: true, completion: nil)
                    
//                }
                
            }
        }else {
            self.view.makeToast("Please select start and end time")
        }
    }
    
}
extension GuestCalenderViewController: UIGestureRecognizerDelegate {
    func gestureRecognizer(_ gestureRecognizer: UIGestureRecognizer, shouldReceive touch: UITouch) -> Bool {
        if touch.view == self.view {
            return true
        }
        return false
    }
}
