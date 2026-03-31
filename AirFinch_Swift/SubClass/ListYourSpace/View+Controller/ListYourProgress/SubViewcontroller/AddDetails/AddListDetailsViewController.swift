
import UIKit
import SwiftyJSON
import Foundation

protocol AddListDelegate {
    func updateResult(_ result: viewResult?)
}

class AddListDetailsViewController: UIViewController {
    
    //MARK:-Outlets
    @IBOutlet weak var stackViewBottomConst: NSLayoutConstraint!
    @IBOutlet weak var saveButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    
    //MARK:-Variables
    var isViewtype = ""
    var viewModel: SettingViewModel?
    var result: viewResult?
    var currentCurrency: CurrencyModel?
    var listVC:ListProgressPage?
    var listViewModel = ListViewModel()
    //Minimum Rental Price
    var priceArr = ["nightly_price","minimum_rental_price","security_deposit"]
    var addressArr = ["location","time_zone","street","apt_suite","city","province","country"]
    var bookingBasic = ["hourly_basis","nightly_basis"]
    var countryVal = CountryResultModel()
    var priceValArr = PriceModel()
    var CalenderModelStuct = CalenderModel()
    var saftyArr = [AmenitiesModel]()
    var timeZoneArr = [TimeZoneModel]()
    var cancellationStr = ""
    var basePrice = ""
    var isInstance = false
    var isAlways = ""
    var myPickerView : UIPickerView!
    var toolBar = UIToolbar()
    // ComPleteList Data
    var selectedCategoryType = ""
    var timer: Timer?
    // PickerView
    var timeArr = [Availability]()
    var checkInTime = ""
    var checkOutTime = ""
    var isEditAvail = false
    var delegate: AddListDelegate?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.CalenderModelStuct.hours_availabletime = ""
        // Do any additional setup after loading the view.
    }
    func configUI() {
        self.navigationController?.isNavigationBarHidden = false
        if isViewtype == "amenities" {
            self.navigationController?.NavigationBarWithBackButtonAndTitle(title: Utility().language().value(forKey: "amenities") as? String ?? "", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        }else {
            self.navigationController?.NavigationBarWithBackButtonAndTitle(title: "", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        }
        
        self.saveButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "save")
        self.saveButton.backgroundColor = UIColor(named: "accent") ?? .white
        self.saveButton.cornerMiniumRadius()
        self.navigationController?.customNavigationBarView(title: "", fColor: "TitleColor", fontName: regular22, vc: self)
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.tableView.register(UINib(nibName: "AddDetailsTableViewCell", bundle: nil), forCellReuseIdentifier: "AddDetailsTableViewCell")
        self.tableView.register(UINib(nibName: "ListDetailsTableViewCell", bundle: nil), forCellReuseIdentifier: "ListDetailsTableViewCell")
        self.tableView.estimatedRowHeight = 50
        self.tableView.rowHeight = UITableView.automaticDimension
        self.loadData()
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(sender:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(sender:)), name: UIResponder.keyboardWillHideNotification, object: nil)

        toolBar = UIToolbar(frame:CGRect(x: 0, y: 0, width: UIScreen.main.bounds.width, height: 50))
        toolBar.barStyle = .default
        toolBar.items = [
        UIBarButtonItem(title: "Done", style: .plain, target: self, action: #selector(doneButtonAct))]
        if let viewRes = self.result {
            self.isInstance = (viewRes.instantBook ?? "") == "true" ? true : false
            self.countryVal = viewRes.country
            updateTimeZoneData()
            //Minimum Rental Price
            self.priceValArr = PriceModel(price: viewRes.price, hour_price: viewRes.hourPrice, security_deposit: viewRes.securityDeposit, currency_id: "\(viewRes.currencyId ?? 1)", weekend_fee: viewRes.weekendFee, cleaning_fee: viewRes.cleaningFee, service_fee: viewRes.serviceFee,minimum_rental: viewRes.minimum_rental,admin_minimum_rental_price: "\(viewRes.admin_minimum_rental_price ?? 0)")
            if isEditAvail == false {
                self.CalenderModelStuct = CalenderModel(night_availabletime: viewRes.nightAvailabletime, hours_availabletime: viewRes.hoursAvailabletime, start_date: "\(viewRes.startDate ?? "")", end_date: "\(viewRes.endDate ?? "")", minimum_stay: "\(viewRes.minimumStay ?? 0)", maximum_stay: "\(viewRes.maximumStay ?? 0)", available_booking: viewRes.availability)
                let nightlyTime = self.CalenderModelStuct.night_availabletime.components(separatedBy: "-")
                self.checkInTime = nightlyTime.first ?? ""
                self.checkOutTime = nightlyTime.last ?? ""
                self.isAlways = viewRes.availability
                
                let timeArr = viewRes.hoursAvailabletime.components(separatedBy: ",")
                self.timeArr.removeAll()
                for time in timeArr {
                    let startEnd = time.components(separatedBy: "-")
                    let start = startEnd.first?.components(separatedBy: ":")
                    let end = startEnd.last?.components(separatedBy: ":")
                    if let sTime = Int(start?.first?.trimmingCharacters(in: .whitespaces) ?? ""), let eTime = Int(end?.first?.trimmingCharacters(in: .whitespaces) ?? "") {
                        self.timeArr.append(Availability(enddate: eTime, startdate: sTime))
                    }
                }
            }
        }
        toolBar.sizeToFit()
    }
    @objc func doneButtonAct() {
        self.view.endEditing(true)
    }
    
    @objc func keyboardWillShow(sender: NSNotification) {
        let info = sender.userInfo!
        let keyboardFrame: CGRect = (info[UIResponder.keyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        self.stackViewBottomConst.constant = 20 + keyboardFrame.height
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
        print(self.stackViewBottomConst.constant)
        self.viewDidLayoutSubviews()
    }
    @objc func keyboardWillHide(sender: NSNotification) {
        self.stackViewBottomConst.constant = 15
        print(self.stackViewBottomConst.constant)
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
        //        self.bgView.frame.size.height = self.view.frame.size.height + keyboardFrame.height
    }
    func loadData() {
        
        if let resultVal = self.result {
            self.saftyArr = resultVal.safetyChecklist
            self.cancellationStr = resultVal.cancellationPolicy
            self.selectedCategoryType = "\(resultVal.category_id ?? 0)"

            if isViewtype == "price" {
                let currency = ["code": resultVal.currencyCode,"id":resultVal.currencyId, "symbol":resultVal.currencySymbol] as [String : Any]
                self.currentCurrency = CurrencyModel(fromJson: JSON(currency))
                self.priceValArr.currency_id = "\(resultVal.currencyId ?? 0)"
                self.updateCurrencyStatus(currency: self.currentCurrency, price: self.priceValArr)
                
            }
            self.tableView.reloadData()
        }
        
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 0 {
                self.navigationController?.popViewController(animated: true)
            }
            else {
            }
        }
    }
    override func viewWillAppear(_ animated: Bool)
    {
        configUI()
    }
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    func convertToJSON(arr: [Int]) -> String {
        let data = try! JSONSerialization.data(withJSONObject: arr, options:.prettyPrinted)
        let jsonStr  = String(data: data, encoding: String.Encoding(rawValue: String.Encoding.utf8.rawValue))
        return (jsonStr ?? "")
    }
    @IBAction func saveButtonAct(_ sender: UIButton) {
        var isTrue = true
        self.view.endEditing(true)
        var param: Parameters = ["user_id": UserDefaultModule().getCurrentUserID()! as String, "list_id":self.result?.listId ?? ""]
        if isViewtype == "title" || isViewtype == "summary" || isViewtype == "price" || isViewtype == "address" {
            let checkStatus = self.checkDetailStatus(param)
            if checkStatus.1 {
                param = checkStatus.0
            }
            else {
                isTrue = false
                self.view.makeToast((Utility().language().value(forKey: checkStatus.2) as? String ?? checkStatus.2))
            }
            if isViewtype == "price"{
                if self.priceValArr.minimum_rental == "" || self.priceValArr.minimum_rental == "0" {
                    isTrue = false
                    self.view.makeToast("Please enter a valid minimum rental price.")
                } else if Int(self.priceValArr.minimum_rental) ?? 0 < (self.result?.admin_minimum_rental_price ?? 0) {
                    isTrue = false
                    self.view.makeToast("Minimum rental price should be at least \(DEFAULT_CURRENCY)\(self.result?.admin_minimum_rental_price ?? 0)")
                }

//                if self.priceValArr.minimum_rental == "" || self.priceValArr.minimum_rental == "0"{
//                    isTrue = true
//                }else if (self.result?.admin_minimum_rental_price ?? 0 >= Int(self.priceValArr.minimum_rental) ?? 0) {
//                    isTrue = false
//                    self.view.makeToast("Minimum rental price should be \(DEFAULT_CURRENCY)\(self.result?.admin_minimum_rental_price ?? 0)")
//                }else{
//                    isTrue = false
//                }
            }
        }
        
        else if isViewtype == "category_list" {
            if self.selectedCategoryType != "" {
                param["category_id"] = self.selectedCategoryType
            }
            else {
                isTrue = false
            }
        }
        else if isViewtype == "amenities" {
            if saftyArr.count > 0 {
                let safeVal = self.saftyArr.map({String($0.id)})
                param["safety_checklist"] = safeVal.joined(separator: ",")
            }
            else {
                isTrue = false
                self.view.makeToast((Utility().language().value(forKey: "choose_all_category") as? String ?? "choose_all_category"))
            }
        }
        else if isViewtype == "cancellation" {
            if self.cancellationStr != "" {
                param["cancellation_policy"] = self.cancellationStr
            }
            else {
                isTrue = false
                self.view.makeToast((Utility().language().value(forKey: "choose_cancellation_policy") as? String ?? "choose_cancellation_policy"))
            }
        }
        else if isViewtype == "booking" {
            if self.isInstance {
                if let cell = self.tableView.cellForRow(at: IndexPath(row: 2, section: 0)) as? AddDetailsTableViewCell {
                    print("text checking: \(cell.textView.text!)")
                    print("text checking123: \(cell.textField.text!)")
                    param["home_rules"] = cell.textField.text!
                }
            }
            self.listVC?.inBookingStatus = true
            
            param["instant_book"] = "\(self.isInstance)"
        }
        else if isViewtype == "calender" {
            let checkStatus = self.checkDetailStatus(param)
            if checkStatus.1 {
                param = checkStatus.0
//                self.view.makeToast("ChekParamsssss")
            }
            else {
                isTrue = false
                self.view.makeToast((Utility().language().value(forKey: checkStatus.2) as? String ?? checkStatus.2))
            }

        }
        if isTrue {
            param["weekend_fee"] = self.priceValArr.weekend_fee
            param["cleaning_fee"] = self.priceValArr.cleaning_fee
            param["service_fee"] = self.priceValArr.service_fee
            param["video_url"] = self.result?.videoUrl ?? ""
            //Minimum Rental Price
            param["minimum_rental"] = self.priceValArr.minimum_rental

            self.listViewModel.createListData(param: param, onSuccess: { (success) in
                print(success)
//                self.listVC?.updateResult(self.listViewModel.viewModel?.result)
                self.delegate?.updateResult(self.listViewModel.viewModel?.result)
                self.navigationController?.popViewController(animated: true)
            }) { (failure) in
                print(failure)
            }
        }
    }
    
    @IBAction func datePickerAct(_ sender: UIDatePicker) {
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
extension AddListDetailsViewController: UITableViewDelegate, UITableViewDataSource {
    
    // Number of Rows Per Section
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isViewtype == "price" {
            return self.priceArr.count
        }
        else if isViewtype == "address" {
            return self.addressArr.count
        }
        else if isViewtype == "amenities" {
           
                return (self.viewModel?.adminListData?.result.safetyChecklist.count ?? 0)
           
        }
        else if isViewtype == "cancellation" {
            return self.viewModel?.adminListData?.result.cancellationPolicy.count ?? 0
        }
        else if isViewtype == "booking" {
            if isInstance {
                return 3
            }
            return 2
        }
        else if isViewtype == "edit_booking_basic" {
            return self.bookingBasic.count
        }
        else if isViewtype == "category_list" {
            return self.viewModel?.adminListData?.result.categoryType.count ?? 0
        }
        else if isViewtype == "calender" {
//            if (self.result?.durationType ?? "") == "pernight" {
            if section == 0 {
                return 2
            }else {
                return 1
            }
                
//            }
//            else {
//                if section == 1 {
//                    return 1
//                }
//
//                return 2
//            }
        }
        return 1
    }
    
    // Row Height
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if isViewtype == "title" || isViewtype == "summary" || isViewtype == "price" || isViewtype == "address" {
            return UITableView.automaticDimension
        }
        if isViewtype == "amenities" || isViewtype == "category_list" {
            return UITableView.automaticDimension
        }
        return UITableView.automaticDimension
    }
    
    // HeaderView
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView.init(frame: CGRect.init(x: 0, y: 0, width: tableView.frame.width, height: 50))
        headerView.backgroundColor = .clear
        let btn = UIButton()
        btn.frame = CGRect.init(x: 15, y: 0, width: tableView.frame.width - 30, height: 50)
        btn.titleLabel?.font = UIFont(name: boldFontName, size: 20)
        btn.isUserInteractionEnabled = false
        btn.contentHorizontalAlignment = .leading
        btn.titleLabel?.textAlignment = .left
        btn.setTitleColor(UIColor(named: "TitleColor"), for: .normal)
        btn.titleLabel?.lineBreakMode = .byWordWrapping
        var titleStr = ""
        if isViewtype == "calender" {
            if section == 0 {
                titleStr = (Utility().language().value(forKey: "show_guest") as? String ?? "")
            }
            else if section == 1 {
//                if (self.result?.durationType ?? "") == "pernight" {
                    titleStr = (Utility().language().value(forKey: "calender_settings") as? String ?? "")
//                }
//                else {
//                    titleStr = (Utility().language().value(forKey: "choosehour") as? String ?? "")
//                }
            }
            else if section == 2 {
                btn.titleLabel?.font = UIFont(name: boldFontName, size: 18)
                titleStr = (Utility().language().value(forKey: "show_guest_checkin_status") as? String ?? "")
            }
        }
        else if isViewtype == "cancellation" {
            titleStr = (Utility().language().value(forKey: "cancellation_policy") as? String ?? "")
        }
        else if isViewtype == "booking" {
            titleStr = (Utility().language().value(forKey: "choose_guest_book") as? String ?? "")
        }
        else {
            return nil
        }
        btn.setTitle(titleStr, for: .normal)
        headerView.addSubview(btn)
        return headerView
    }
    
    // Number of Section
    func numberOfSections(in tableView: UITableView) -> Int {
        if isViewtype == "amenities" {
            return 1
        }
        else if isViewtype == "calender" {
//            if (self.result?.durationType ?? "") == "pernight" {
                return 2
//            }
//            else {
//                return 2
//            }
        }
        
        return 1
    }
    
    // HeaderView Height
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if isViewtype == "calender" || isViewtype == "cancellation" || isViewtype == "booking"{
            return 60
        }
        return 1
    }
    // Cell For Row
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if isViewtype == "title" || isViewtype == "summary" || isViewtype == "price" || isViewtype == "address" {
            let cell = tableView.dequeueReusableCell(withIdentifier: "AddDetailsTableViewCell") as! AddDetailsTableViewCell
            cell.textView.isHidden = true
            cell.textFieldStackView.isHidden = false
            cell.textField.inputAccessoryView = toolBar
            cell.addDetailVC = self
            if isViewtype == "title" {
                cell.textView.isHidden = true
                cell.textFieldStackView.isHidden = false
                cell.loadListDetails(title: isViewtype, viewType: isViewtype, index: indexPath.row)
                cell.textField.text = self.result?.listName
                //                    self.listViewModel.viewModel?.result.listName
            }
            if isViewtype == "summary" {
                cell.textView.isHidden = false
                cell.textFieldStackView.isHidden = true
                cell.loadListDetails(title: isViewtype, viewType: isViewtype, index: indexPath.row)
                cell.textView.text = self.result?.descriptionField
            }
            else if isViewtype == "price" {
                cell.priceValArr = self.priceValArr
                cell.countryModel = self.countryVal
                cell.textField.keyboardType = .decimalPad
                var priceStr = self.priceArr[indexPath.row]
                if indexPath.row == 0 {
                    priceStr = "price_per_day"
                }
                cell.loadPriceDetails(title: priceStr, viewType: isViewtype, index: indexPath.row, result: self.viewModel?.adminListData?.result, currency: self.currentCurrency, basePrice: self.basePrice, viewResult: self.priceValArr, durationType: self.result?.durationType ?? "")
            }
            else if isViewtype == "address" {
                if indexPath.row == self.addressArr.count - 1 {
                    cell.textField.keyboardType = .decimalPad
                }
                else {
                    cell.textField.keyboardType = .alphabet
                }
                if let result = self.viewModel?.adminListData?.result {
                    cell.loadAddressDetails(title: self.addressArr[indexPath.row], viewType: isViewtype, index: indexPath.row, result: result, viewResult: self.countryVal, timeZoneArr: self.timeZoneArr)
                }
            }
            cell.refreshData = {
                UIView.setAnimationsEnabled(false)
                self.tableView.beginUpdates()
                self.tableView.endUpdates()
                UIView.setAnimationsEnabled(true)
            }
            return cell
        }
        else {
            let cell = self.tableView.dequeueReusableCell(withIdentifier: "ListDetailsTableViewCell") as! ListDetailsTableViewCell
            cell.addDetailVC = self
            cell.priceTextField.inputAccessoryView = toolBar
            
            if isViewtype == "amenities" {
                cell.descLabel.isHidden = true
                cell.dividerView.isHidden = true
                cell.checkBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
                cell.contentView.transform = CGAffineTransform(scaleX: -1, y: 1)
                cell.titleLabel.transform = CGAffineTransform(scaleX: -1, y: 1)
                cell.checkBoxButton.transform = CGAffineTransform(scaleX: -1, y: 1)
                cell.titleLabel.textAlignment = .left
                cell.loadAddDetailsData(title: (self.viewModel?.adminListData?.result.safetyChecklist[indexPath.row].name ?? ""), desc: "")
                    if(self.saftyArr.contains(where: {$0.id == self.viewModel?.adminListData?.result.safetyChecklist[indexPath.row].id})) {
                        cell.checkBoxButton.setImage(#imageLiteral(resourceName: "primary_checkbox"), for: .normal)
                    cell.checkBoxButton.tintColor = UIColor(named: "accent") ?? .white

                    }
//                }
            }
            
            else if isViewtype == "category_list" {
                cell.descLabel.isHidden = true
                cell.dividerView.isHidden = true
                cell.checkBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
                if let categoryType = self.viewModel?.adminListData?.result.categoryType[indexPath.row] {
                    cell.loadAddDetailsData(title: categoryType.name, desc: "")
                    if "\(categoryType.id ?? 0)" == self.selectedCategoryType {
                        cell.checkBoxButton.setImage(#imageLiteral(resourceName: "primary_checkbox"), for: .normal)
                    }
                    else {
                        cell.checkBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
                    }
                }
                
            }
            
            else if isViewtype == "calender" {
                cell.descLabel.isHidden = false
                cell.dividerView.isHidden = false
                cell.oneTimeView.isHidden = true
                if indexPath.section == 0 {
                    cell.checkBoxButton.isHidden = false
                    if indexPath.row == 0 {
                        cell.loadAddDetailsData(title: (Utility().language().value(forKey: "always") as? String ?? ""), desc: (Utility().language().value(forKey: "always_des") as? String ?? ""))
                        cell.oneTimeView.isHidden = true
                    }
                    else {
                        cell.loadAddDetailsData(title: (Utility().language().value(forKey: "onetime") as? String ?? ""), desc: (Utility().language().value(forKey: "onetime_des") as? String ?? ""))
                    }
                    if self.isAlways == "always" && indexPath.row == 0{
                        cell.checkBoxButton.setImage(#imageLiteral(resourceName: "primary_checkbox"), for: .normal)
                        cell.checkBoxButton.tintColor = UIColor(named: "accent") ?? .white
                        self.CalenderModelStuct.available_booking = "always"
                    }
                    else if self.isAlways == "onetime" && indexPath.row == 1{
                        cell.checkBoxButton.setImage(#imageLiteral(resourceName: "primary_checkbox"), for: .normal)
                        cell.checkBoxButton.tintColor = UIColor(named: "accent") ?? .white

                        self.CalenderModelStuct.available_booking = self.isAlways
                        
                        if self.CalenderModelStuct.start_date != "" && self.CalenderModelStuct.end_date != "" {
                            cell.startDateLabel.text = "\(Utility().timeStampWithDateFormat(timeStamp: self.CalenderModelStuct.start_date ?? "", dateFormat: "MM/dd/YYYY"))"
                            let EndDate = cell.startDateLabel.text ?? ""
                            print("EndDate ===> \(EndDate)")
                            cell.endDateLabel.text = "\(Utility().timeStampWithDateFormat(timeStamp: self.CalenderModelStuct.end_date ?? "", dateFormat: "MM/dd/YYYY"))"
                        }
                        
                        cell.oneTimeView.isHidden = false
                    }
                    else {
                        self.CalenderModelStuct.available_booking = "always"
                        cell.oneTimeView.isHidden = true
                        cell.checkBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
                    }
                }
                else if indexPath.section == 1 {
                    cell.priceTextField.isHidden = false
                    cell.priceTextField.isUserInteractionEnabled = true
                    cell.priceTextField.keyboardType = .decimalPad
                    cell.checkBoxButton.isHidden = true
//                    if (self.result?.durationType ?? "") == "pernight" {
                        if indexPath.row == 0 {
                            cell.loadMinMaxData(title: (Utility().language().value(forKey: "minimumstay") as? String ?? ""), calender: self.CalenderModelStuct, index: indexPath, durationType: self.result?.durationType ?? "",type:"minimum_stay")
                        }
//                        else {
//                            cell.loadMinMaxData(title: (Utility().language().value(forKey: "maximumstay") as? String ?? ""), calender: self.CalenderModelStuct, index: indexPath, durationType: self.result?.durationType ?? "")
//                        }
//
//                    }
//                    else {
//                        cell.priceTextField.isUserInteractionEnabled = true
//                        cell.checkBoxButton.isHidden = true
//                        cell.descLabel.isHidden = true
//                        if self.timeArr.count > 0{
//                            cell.collectionView.isHidden = false
//                        }
//
//                        cell.calenderDetailsView(title: (Utility().language().value(forKey: "start_end_time") as? String ?? ""), desc: "", timeArray: self.timeArr)
//                        cell.checkBoxButton.addTarget(self, action: #selector(self.addButtonAct(_:)), for: .touchUpInside)
//                    }
                }
//                else {
////                    cell.priceTextField.isUserInteractionEnabled = false
//                    cell.delegate = self
//                    cell.checkBoxButton.isHidden = true
//                    if indexPath.row == 0 {
////                        let titleStr =
//                        cell.loadMinMaxData(title: (Utility().language().value(forKey: "checkin") as? String ?? ""), calender: self.CalenderModelStuct, index: indexPath, durationType: self.result?.durationType ?? "")
//                    }
//                    else {
//                        cell.loadMinMaxData(title: (Utility().language().value(forKey: "checkout") as? String ?? ""), calender: self.CalenderModelStuct, index: indexPath, durationType: self.result?.durationType ?? "")
//                    }
//                }
                cell.startEndDateButton.addTarget(self, action: #selector(self.DatePickerButtonAct(_:)), for: .touchUpInside)
            }
            else if isViewtype == "cancellation" {
                cell.descLabel.isHidden = false
                cell.dividerView.isHidden = false
                cell.loadAddDetailsDataCP(title: (self.viewModel?.adminListData?.result.cancellationPolicy[indexPath.row].name ?? ""), desc: (self.viewModel?.adminListData?.result.cancellationPolicy[indexPath.row].descriptionField ?? ""))
                if self.cancellationStr == "\(self.viewModel?.adminListData?.result.cancellationPolicy[indexPath.row].id ?? 0)" {
                    cell.checkBoxBTNforcancelation.tintColor = UIColor(named: "accent") ?? .white
                    cell.checkBoxBTNforcancelation.setImage(#imageLiteral(resourceName: "primary_checkbox"), for: .normal)
                }
                else {
                    cell.checkBoxBTNforcancelation.tintColor = UIColor(named: "TitleColor") ?? .white
                    cell.checkBoxBTNforcancelation.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
                }
            }
            else {
                
                cell.descLabel.isHidden = false
                cell.dividerView.isHidden = false
                if indexPath.row == 0 {
                    cell.loadAddDetailsData(title: (Utility().language().value(forKey: "guest_book_instantly") as? String ?? ""), desc: (Utility().language().value(forKey: "instant_guest_des") as? String ?? ""))
                }
                else if indexPath.row == 1{
                    cell.loadAddDetailsData(title: (Utility().language().value(forKey: "review_each_request") as? String ?? ""), desc: (Utility().language().value(forKey: "review_request_des") as? String ?? ""))
                }
                else {
                    let cell = tableView.dequeueReusableCell(withIdentifier: "AddDetailsTableViewCell") as! AddDetailsTableViewCell
                    cell.loadListDetails(title: "house_rules", viewType: isViewtype, index: indexPath.row)
                    cell.textField.text = self.result?.homeRules ?? ""
                    cell.refreshData = {
                        UIView.setAnimationsEnabled(false)
                        self.tableView.beginUpdates()
                        self.tableView.endUpdates()
                        UIView.setAnimationsEnabled(true)
                    }
                    return cell
                }
                if self.isInstance && indexPath.row == 0 {
                    cell.checkBoxButton.tintColor = UIColor(named: "accent") ?? .white

                    cell.checkBoxButton.setImage(#imageLiteral(resourceName: "primary_checkbox"), for: .normal)
                }
                else if !(self.isInstance) && indexPath.row == 1 {
                    cell.checkBoxButton.tintColor = UIColor(named: "accent") ?? .white
                    cell.checkBoxButton.setImage(#imageLiteral(resourceName: "primary_checkbox"), for: .normal)
                }
                else {
                    cell.checkBoxButton.tintColor = UIColor(named: "TitleColor") ?? .white
                    cell.checkBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
                }
            }
            return cell
        }
    }
    @objc func removeAct(_ sender: Int) {
        if timeArr.count > sender {
            self.timeArr.remove(at: sender)
            self.tableView.reloadData()
        }

    }
    @objc func addButtonAct(_ sender: UIButton) {
        isEditAvail = true
        let pageObj = TimeCalenderViewController()
        pageObj.delegate = self
        pageObj.timeArr = self.timeArr
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if isViewtype == "title" || isViewtype == "summary" || isViewtype == "price" || isViewtype == "address" {
             if isViewtype == "price" {
                if indexPath.row == 2 {
                    let cell = tableView.cellForRow(at: indexPath) as! AddDetailsTableViewCell
                    if cell.dropDown.isHidden {
                        cell.dropDown.show()
                    }
                    else {
                        cell.dropDown.hide()
                    }
                }
                
            }
            else if isViewtype == "address" {
                if indexPath.row == 1 {
                    let cell = tableView.cellForRow(at: indexPath) as! AddDetailsTableViewCell
                    if cell.dropDown.isHidden {
                        cell.dropDown.show()
                    }
                    else {
                        cell.dropDown.hide()
                    }
                }
            }
        }
        else {
            if let cell = self.tableView.cellForRow(at: indexPath) as? ListDetailsTableViewCell {
                if cell.isSelect == false && isViewtype != "calender"{
                    cell.isSelect = true
                    cell.checkBoxButton.setImage(#imageLiteral(resourceName: "primary_checkbox"), for: .normal)
                    cell.checkBoxButton.tintColor = UIColor(named: "accent") ?? .white
                }
                else if isViewtype != "calender" {
                    cell.isSelect = false
                    cell.checkBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
                    cell.checkBoxButton.tintColor = UIColor(named: "TitleColor") ?? .white

                }
                if let result = self.viewModel?.adminListData?.result {
                    
                    // Add Amenities into Array
                    if isViewtype == "amenities" {
                        if cell.isSelect {
                            self.saftyArr.append(result.safetyChecklist[indexPath.row])
                        }
                        else {
                            if (self.saftyArr.contains(where: {$0.id == result.safetyChecklist[indexPath.row].id})) {
                                self.saftyArr.removeAll(where: {$0.id == result.safetyChecklist[indexPath.row].id})
                                
                            }
                        }
                    }
                    else if isViewtype == "cancellation" {
                        if cell.isSelect {
                            self.cancellationStr = "\(result.cancellationPolicy[indexPath.row].id ?? 0)"
                        }
                        else {
                            // Cancellation Policy does not have deselect Option
                            cell.checkBoxButton.setImage(#imageLiteral(resourceName: "primary_checkbox"), for: .normal)
                            cell.checkBoxButton.tintColor = UIColor(named: "accent") ?? .white

                            cell.isSelect = true
                            self.cancellationStr = "\(result.cancellationPolicy[indexPath.row].id ?? 0)"
                        }
                        self.tableView.reloadData()
                    }
                        else if isViewtype == "booking" {
                            if indexPath.row == 0 && cell.isSelect == true {
                                self.isInstance = true
                            }
                            else if indexPath.row == 1 {
                                self.isInstance = false
                            }
                            self.tableView.reloadData()
                        }
                    else if isViewtype == "category_list" {
                        self.selectedCategoryType = "\(self.viewModel?.adminListData?.result.categoryType[indexPath.row].id ?? 0)"
                        self.tableView.reloadData()
                    }
                    else if isViewtype == "calender" {
                        if indexPath.section == 0 {
                            if indexPath.row == 0  {
                                self.isAlways = "always"
                            }
                            else if indexPath.row == 1 {
                                self.isAlways = "onetime"
                            }
                            self.tableView.reloadData()
                        }
                        else if indexPath.section == 2 {
                            self.view.endEditing(true)
                            if indexPath.row == 0 {
                                self.checkInTime = ""
                            }
                        }
                    }
                }
            }
        }
    }
    @objc func DatePickerButtonAct(_ sender: UIButton) {
        let pageObj = DatePickerViewController()
        pageObj.isFormBooking = 1
        pageObj.delegate = self
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
}
extension AddListDetailsViewController: datePickerDelegate {
    func clearFilterData() {
    
    }
    
    func AvailableBlockAct(_ selectedDate: [CalendarBlockModel], calenderModel: CalendarResultModel) {
        
    }
    
    func reviewAndPayData(startDate: String, endDate: String, type: String, bookingTime: String, viewModel: ViewDetailsModel?, guestCount: Int) {
        
    }
    
    func filterViewData(_ filterStruct: FilterData, dateFilter: String) {
        
    }
    
    func datePickerAct(_ startDate: Date, _ endDate: Date) {
        let calendar = Calendar.current
        let endNewDate = calendar.date(bySettingHour: 23, minute: 59, second: 0, of: endDate)
        print("endNewDate : \(endNewDate?.timeIntervalSince1970 ?? 0.0)") // This is for update the day with end
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "yyyy-MM-dd"
        let start = startDate.timeIntervalSince1970
        self.CalenderModelStuct.start_date = "\(start)"
        let end = (endNewDate ?? endDate).timeIntervalSince1970
        self.CalenderModelStuct.end_date = "\(end)"
        self.isAlways = "onetime"
        self.isEditAvail = true
        print("Start Date : \(start) | End Date : \(end)")
        self.tableView.reloadData()
    }
}
extension AddListDetailsViewController {
    func checkDetailStatus(_ params: Parameters) -> (Parameters, Bool, String) {
        var isTrue = true
        var param = params
        var err = ""
        if isViewtype == "title" {
            let indexPath = IndexPath(row: 0, section: 0)
            let cell = self.tableView.cellForRow(at: indexPath) as! AddDetailsTableViewCell
            if cell.textField.text == "" {
                isTrue = false
                err = " \(Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields")"
                
            }
            else {
                param["list_name"] = cell.textField.text!
            }
            return(param, isTrue, err)
        }
        else if isViewtype == "summary" {
            let indexPath = IndexPath(row: 0, section: 0)
            let cell = self.tableView.cellForRow(at: indexPath) as! AddDetailsTableViewCell
            if cell.textView.text == "" {
                isTrue = false
                err = " \(Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields")"
                
            }
            else {
                param["list_des"] = cell.textView.text!
            }
            return(param, isTrue, err)
        }
        else if isViewtype == "price" {
            let priceValue = Double(self.priceValArr.price) ?? -0.0
            if (self.priceValArr.price != "" || self.priceValArr.hour_price != "") && priceValue > 0{
                
                param["price"] = self.priceValArr.price
                if self.priceValArr.security_deposit != "" {
                                    param["security_deposit"] = self.priceValArr.security_deposit
                                }
                                else {
                                    param["security_deposit"] = "0"
                                }
//                var priceAmt = Double(self.priceValArr.price) ?? 0
//                var titleString = "Price"
////                if (self.result?.durationType ?? "") != "pernight" {
//                    priceAmt = Double(self.priceValArr.hour_price) ?? 0
//                    titleString = "Hourly Price"
////                }
//                let basePriceAmt = Double(self.basePrice) ?? 0
//                if priceAmt < basePriceAmt {
//                    isTrue = false
//                    err = titleString + " \(Utility().language().value(forKey: "greater_than_baseprice") as? String ?? "greater_than_baseprice")"
//                    return(param, isTrue, err)
//                }
//                else {
//                    param["price"] = self.priceValArr.price
//                    param["hour_price"] = self.priceValArr.hour_price
//                }
//                if self.priceValArr.weekend_fee != "" {
//                    let weekendPrice = Double(self.priceValArr.weekend_fee) ?? 0
//                    param["weekend_fee"] = self.priceValArr.weekend_fee
//                    let basePriceAmt = Double(self.basePrice) ?? 0
//
//                    if priceAmt == weekendPrice {
//                        isTrue = false
//                        err = "\(Utility().language().value(forKey: "weekend_price") as? String ?? "weekend_price")" + " \(Utility().language().value(forKey: "not_equal_weekend_price") as? String ?? "not_equal_weekend_price")"
//                        return(param, isTrue, err)
//                    }
//                    else if weekendPrice < basePriceAmt {
//                        let TitleString = "weekend_price"
//                        isTrue = false
//                        err = TitleString + " \(Utility().language().value(forKey: "greater_than_baseprice") as? String ?? "greater_than_baseprice")"
//                        return(param, isTrue, err)
//                    }
//                }
//                if self.priceValArr.security_deposit != "" {
//                    param["security_deposit"] = self.priceValArr.security_deposit
//                }
//                else {
//                    param["security_deposit"] = "0"
//                }
//                if self.priceValArr.currency_id != "" {
//                    param["currency_id"] = self.priceValArr.currency_id
//                }
//                else {
//                    isTrue = false
//                    err = "\(Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields")"
//                    return(param, isTrue, err)
//                }
//                if self.priceValArr.cleaning_fee != "" && self.priceValArr.cleaning_fee.lowercased() != "free"{
//                    param["cleaning_fee"] = self.priceValArr.cleaning_fee
//                }
//                else {
//                    isTrue = false
//                    err = "\(Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields")"
//                    return(param, isTrue, err)
//                }
//                if self.priceValArr.service_fee != "" && self.priceValArr.service_fee.lowercased() != "free" {
//                    param["service_fee"] = self.priceValArr.service_fee
//                }
//                else {
//                    isTrue = false
//                    err = "\(Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields")"
//                    return(param, isTrue, err)
//                }
            }
            else {
                isTrue = false
                err =  (priceValue == 0.0 && !self.priceValArr.price.isEmpty) ? (Utility().language().value(forKey: "daily_price_not_zero") as? String ?? "daily_price_not_zero") : " \(Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields")"
                return(param, isTrue, err)
            }
        }
        else if isViewtype == "address" {
            if  self.countryVal.countryName != "" && self.countryVal.address != "" &&  self.countryVal.timeZone != "" && self.countryVal.city != "" && self.countryVal.state != ""/* && self.countryVal.zipcode != ""*/ && self.countryVal.aptAddress != "" && self.countryVal.streetAddress != ""{
                param["country_id"] = self.countryVal.countryId
                param["street_address"] = self.countryVal.streetAddress
                param["apt_address"] = self.countryVal.aptAddress
                param["city"] = self.countryVal.city
                param["state"] = self.countryVal.state
                param["timezone_id"] = self.countryVal.timezoneId
                param["latitude"] = self.countryVal.lat
                param["longitude"] = self.countryVal.lon
//                param["zipcode"] = self.countryVal.zipcode
            }
            else {
                isTrue = false
                err = " \(Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields")"
                return(param, isTrue, err)
            }
        }
        else if isViewtype == "calender" {
            let val = self.CalenderModelStuct.night_availabletime.trimmingCharacters(in: .whitespaces)
            let nightTimeArray = val.components(separatedBy: "-")
            print("\(String(describing: self.CalenderModelStuct.available_booking)) true \(String(describing: self.CalenderModelStuct.minimum_stay)) true \(nightTimeArray.count) true \(String(describing: nightTimeArray.last))")
            let minStayStr = self.CalenderModelStuct.minimum_stay ?? ""
            let onlyNumberStr = minStayStr.components(separatedBy: " ").first ?? ""
            let minimumStay_value = (Int(onlyNumberStr) ?? 0) > 0

            if (self.CalenderModelStuct.available_booking != "" && minimumStay_value) {
//                if (self.CalenderModelStuct.available_booking == "onetime") {
//                    let date1 = Date(timeIntervalSince1970: (Double(self.CalenderModelStuct.start_date) ?? Double(0)))
//                    let date2 = Date(timeIntervalSince1970: (Double(self.CalenderModelStuct.end_date) ?? Double(0)))
//                    let diffInDays = Calendar.current.dateComponents([.day], from: date1, to: date2).day
//                    if (Int(self.CalenderModelStuct.minimum_stay ?? "") ?? 0) > (Int(self.CalenderModelStuct.maximum_stay ?? "") ?? 0) {
//                        isTrue = false
//                        err = " \(Utility().language().value(forKey: "min_stay_cannot_be_higher_tyen_maximum_stay") as? String ?? "min_stay_cannot_be_higher_tyen_maximum_stay")"
//                        return(param, isTrue, err)
//                    }
//                    else if (diffInDays ?? 0) < (Int(self.CalenderModelStuct.maximum_stay ?? "") ?? 0) {
//                        isTrue = false
//                        err = " \(Utility().language().value(forKey: "please_enter_exact_maximum_day") as? String ?? "please_enter_exact_maximum_day")"
//                        return(param, isTrue, err)
//                    }
//
//                }
                param["available_booking"] = self.CalenderModelStuct.available_booking
                param["minimum_stay"] = self.CalenderModelStuct.minimum_stay
//                param["maximum_stay"] = self.CalenderModelStuct.maximum_stay
                param["night_availabletime"] = self.CalenderModelStuct.night_availabletime
                param["start_date"] = self.CalenderModelStuct.start_date
                param["end_date"] = self.CalenderModelStuct.end_date

                var timeData = [String]()
                let timeValArr = self.timeArr.sorted(by: { $0.startdate < $1.startdate })
                for i in timeValArr {
                    timeData.append("\(i.startdate ?? 0):00-\(i.enddate ?? 0):00")
                }
                let timeString = timeData.joined(separator: ",")
                self.CalenderModelStuct.hours_availabletime = timeString
                param["hours_availabletime"] = self.CalenderModelStuct.hours_availabletime
            }else {
                isTrue = false
                let errMsg = (Int(self.CalenderModelStuct.minimum_stay) ?? -1) == 0
                err = errMsg ? "\(Utility().language().value(forKey: "minimum_rental_set_zero") as? String ?? "minimum_rental_set_zero")" : " \(Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields")"
                return(param, isTrue, err)
            }
        }
        return(param, isTrue, err)
    }
    func updateCurrencyStatus(currency: CurrencyModel?, price: PriceModel) {
        self.priceValArr = price
        self.currentCurrency = currency

        self.tableView.reloadData()

    }
    
    func updateCountryStatus(countryVal: CountryResultModel, index: Int) {
        self.countryVal = countryVal
        if index == 0 {
            self.updateTimeZoneData()
        }
    }
    
}
extension AddListDetailsViewController {
    func updateValues(price: PriceModel) {
        self.priceValArr = price
        self.tableView.reloadData()
    }
    func updateTimeZoneData() {
        DispatchQueue.main.async {
            self.listViewModel.GetTimeZoneForCountry(country_code: self.countryVal.countryCode, user_id: UserDefaultModule().getCurrentUserID()! as String, onSuccess: { (success) in
                if let timeZone = self.listViewModel.timeZone?.result {
                    self.timeZoneArr = timeZone
                    self.tableView.reloadData()
                }
            }) { (failure) in
                print(failure)
            }
        }
    }
}

extension AddListDetailsViewController: TimeDelegate, calenderPickerDelegate {
    func updateSelectedTime(startTime: Int, endTime: Int) {
        self.timeArr.append(Availability(enddate: endTime, startdate:startTime))
        self.tableView.reloadData()
    }
    func minMaxDayPickerAct(_ night_availabletime: String,ifChecking: Bool, time: String)
    {
        if ifChecking {
            self.checkInTime = time
            self.CalenderModelStuct.night_availabletime = "\(self.checkInTime):00" + "-"
        }
        else {
            self.checkOutTime = time
            self.CalenderModelStuct.night_availabletime = "\(self.checkInTime):00" + "-" + "\(checkOutTime):00"
        }
    }
}
