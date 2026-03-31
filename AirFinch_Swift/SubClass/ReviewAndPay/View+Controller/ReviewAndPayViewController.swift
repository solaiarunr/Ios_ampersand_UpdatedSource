
import UIKit
import Stripe

class ReviewAndPayViewController: UIViewController {

    @IBOutlet weak var detailLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var reviewAndPayStackView: UIStackView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var topViewHeightConst: NSLayoutConstraint!
    
    //MARK:-Variables
    var bookingstatus = ""
    var bookingEndTime = ""
    var detailsModel: ViewDetailsModel?
    var list_id = ""
    var order_id = ""
    var isFromPushNotification = false
    var calendar: Calendar {
        return Utility.calendar
    }
    var guestCount = 1
    var startDate = ""
    var endDate = ""
    var booking_timing = ""
    var type = "reservation"
    var id = ""
    
    var viewModel = ReviewAndPayViewModel()
    var startTime = ""
    var endTime = ""
    var differTime = ""
    var isFromVC = ""
    var stripeModel = StripeDataModel()
    var stripe_currency = ["BIF","CLP","DJF","GNF","JPY","KMF","KRW","MGA","PYG","RWF","UGX","VND","VUV","XAF","XOF","XPF"];
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    
    weak var acceptDelegate: GetStatusUpdate?
    
    var inbox_result: InboxResultModel?
    
    var isUser_Verified = String()
    var profileDataDict = NSMutableDictionary()
    var acceptstatus  = ""

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.configUI()
    }
    func configUI() {
        
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            self.backButton.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
        }
        self.navigationController?.isNavigationBarHidden = true
        self.detailLabel.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .left, text: "")
        
        self.tableView.contentInset = UIEdgeInsets(top: 180, left: 0, bottom: 0, right: 0)
        self.tableView.register(UINib(nibName: "DetailListHeaderTableViewCell", bundle: nil), forCellReuseIdentifier: "DetailListHeaderTableViewCell")
        self.tableView.register(UINib(nibName: "ChooseBookingTableViewCell", bundle: nil), forCellReuseIdentifier: "ChooseBookingTableViewCell")
        self.tableView.register(UINib(nibName: "ReviewAndPayTableViewCell", bundle: nil), forCellReuseIdentifier: "ReviewAndPayTableViewCell")
       
        getBookTimeViaChatPage()
        self.loadData()
    }
    @IBAction func backButtonAct(_ sender: UIButton) {
        if isFromPushNotification {
          self.appDelegate.hostTabbarSettings(0)
        }else {
            self.navigationController?.popViewController(animated: true)
        }
        
    }
    // for custom phase II
    func getBookTimeViaChatPage(){
        if let inbox_result,self.type == "inquiry"{
            if let start_date = inbox_result.startDate,let end_Date = inbox_result.endDate{
                let hour = Double((end_Date - start_date)) / 3600.0
                self.booking_timing = hour.removeZerosFromEnd(min: 1)
            }
        }
    }
    func loadData() {
        self.tableView.isHidden = true
        Utility().startAnimation(viewController: self)
        self.viewModel.GetBookingDetails(user_id: (UserDefaultModule().getCurrentUserID() as String? ?? ""), list_id: self.list_id, type: self.type, start_date: self.startDate, end_date: self.endDate, booking_timing: self.booking_timing, guest_count: "\(self.guestCount)", id: self.id ,reservation_id:self.order_id, onSuccess: { (success) in
            if let res = self.viewModel.reviewModel?.result {
                self.getverifedDetails()
                //var totalStr = "\(String(format: "%.1f", res.totalDays ?? 0)) "
                var totalStr = res.totalDays.removeZerosFromEnd()
                self.acceptstatus = res.status  ?? ""
                if res.totalDays < 1 {
                  //  let days:Int = Int(24 * res.totalDays)
                    let days:Double = Double(24 * res.totalDays)
                    totalStr = "\(days)"
                }else {
                    
                }
                   // totalStr = "Per day" + " "
                let currency = self.appDelegate.isGuest ? (res.currency ?? "") : (res.listCurrency ?? "")
               // let currencyCode = self.appDelegate.isGuest ? (res.currencyCode ?? "") : (res.currencyCode ?? "")
                var desc = ""
                if res.hostId != "\((UserDefaultModule().getCurrentUserID() ?? ""))" {
                   // desc = String(format: "%.2f", Double(res.grandTotal ?? "0") ?? 0)
                    desc = (Double(res.grandTotal) ?? 0.0).removeZerosFromEnd(min: 2)
                    
                }else {
                    let commissionfee = Double(res.commissionFee ?? 0)
                    let stayfee = Double(res.stayFee ?? 0)
                    let securityfee = Double(res.securityDeposit ?? 0)
                    let total = (stayfee - commissionfee) + securityfee
                    print("total fees: \(total)")
                   // desc = String(format: "%.2f", Double(total))
                    desc = Double(total).removeZerosFromEnd(min: 2)
                }

                print("res.totalDays:\(String(describing: res.totalDays))")
                print("totalStr:\(totalStr)")
                if res.totalDays < 1{
                    
                    /*
                    if Double(totalStr) ?? 0 <= 1 || Double(totalStr) ?? 0 <= 1.0{
                        self.detailLabel.text = totalStr + "\(" hr. ")" + "\(currencyCode) \(desc)"
                    }else{
                        self.detailLabel.text = totalStr + "\(" hrs. ")" + "\(currencyCode) \(desc)"
                    }
                    */
                    
                    let isoDate = "\(Utility().timeStampWithDateFormat(timeStamp: "\(res.startDate ?? 0)", dateFormat: "MM/dd/yyyy HH:mm"))"
                    let isoDate1 = "\(Utility().timeStampWithDateFormat(timeStamp: "\(res.endDate ?? 0)", dateFormat: "MM/dd/yyyy HH:mm"))"
                    
                    print("isoDate:\(isoDate) isoDate1:\(isoDate1)")
                    let dateFormatter = DateFormatter()
                    dateFormatter.timeZone = TimeZone.current
                 //   dateFormatter.locale = Locale(identifier: "en_US_POSIX") // set locale to reliable US_POSIX
                    dateFormatter.dateFormat = "MM/dd/yyyy HH:mm"
                    let date = dateFormatter.date(from:isoDate)
                    let date1 = dateFormatter.date(from:isoDate1)
                    print("date:\(date) date1:\(date1)")
                    let diff = self.calendar.dateComponents([.hour], from: date!, to: date1!).hour
                    let diff1 = self.calendar.dateComponents([.minute], from: date!, to: date1!).minute
                    let diff2 : Double = Double((Double(diff1 ?? 0))/60)
                    
                    print("diff:\(diff ?? 0) \(Double(diff ?? 0) <= 1) \(Double(diff ?? 0) <= 1.0)")
                /*
                    var format = ""
                    if (diff1 ?? 0)%60 == 0{
                        format = "0f"
                    }else {
                        format = "1f"
                    }
                    
                    if (diff2 <= 1 || diff2 <= 1.0) && (Double(totalStr) ?? 0 <= 1 || Double(totalStr) ?? 0 <= 1.0){
                        self.detailLabel.text = "\(String(format: "%.\(format)", diff2))" + "\(" hr. ")" + "\(currency) \(desc)"
                    }else{
                        self.detailLabel.text = "\(String(format: "%.\(format)", diff2))" + "\(" hrs. ")" + "\(currency) \(desc)"
                    }
                 */
                    
                    if (diff2 <= 1 || diff2 <= 1.0) && (Double(totalStr) ?? 0 <= 1 || Double(totalStr) ?? 0 <= 1.0){
                        self.detailLabel.text = "\(Double(diff2).removeZerosFromEnd())" + "\(" hr . ")" + "\(currency) \(desc)"
                    }else{
                        self.detailLabel.text = "\(Double(diff2).removeZerosFromEnd())" + "\(" hrs . ")" + "\(currency) \(desc)"
                    }
                }else if res.totalDays == 1{
                    self.detailLabel.text = totalStr + "\(" day . ")" + "\(currency) \(desc)"
                }else {
                    self.detailLabel.text = totalStr + "\(" days . ")" + "\(currency) \(desc)"
                }
                
                if let status = self.viewModel.reviewModel?.result.status, status != "" {
                    var claim_status = self.viewModel.reviewModel?.result.admin_claim_status
                    if status.lowercased() == "claimed"{
                        
                        switch claim_status{
                        case "requested":
                            self.titleLabel.config(color: UIColor(named: "White") ?? .white, font: fontsemi25, align: .left, text: "claim_request")
                            
                        case "approved":
                            self.titleLabel.config(color: UIColor(named: "White") ?? .white, font: fontsemi25, align: .left, text: "claim_approved")

                        case "declined":
                            self.titleLabel.config(color: UIColor(named: "White") ?? .white, font: fontsemi25, align: .left, text: "claim_declined")
                            
                        default:
                            self.titleLabel.config(color: UIColor(named: "White") ?? .white, font: fontsemi25, align: .left, text: status.capitalized)
                        }
                        

                    }else{
                        
                        self.titleLabel.config(color: UIColor(named: "White") ?? .white, font: fontsemi25, align: .left, text: status.capitalized)
                    }

                }
                else {
                    self.titleLabel.config(color: UIColor(named: "White") ?? .white, font: fontsemi25, align: .left, text: "review_pay")
                }
                
                if self.type == "inquiry"{
                    self.list_id = res.listId ?? ""
                    self.startDate = Utility().timeStampWithDateFormat(timeStamp: "\(res.startDate ?? 0)", dateFormat: "MM/dd/yyyy HH:mm")
                    self.endDate = Utility().timeStampWithDateFormat(timeStamp: "\(res.endDate ?? 0)", dateFormat: "MM/dd/yyyy HH:mm")
                                
                    let dateFormatter = DateFormatter()
                    dateFormatter.dateFormat = "MM/dd/yyyy HH:mm"
                    let date = dateFormatter.date(from:self.startDate)!
                    let date1 = dateFormatter.date(from:self.endDate)!
                    let diff = self.calendar.dateComponents([.hour], from: date, to: date1).hour
                    let diff1 = self.calendar.dateComponents([.minute], from: date, to: date1).minute
                    
                    let diff2 : Double = Double((Double(diff1 ?? 0))/60)
                    print("startDate:\(self.startDate) endDate:\(self.endDate) diff2:\(diff2)")
                    self.booking_timing = "\(diff2)"
                }
            }
            
            Utility().stopAnimation(viewController: self)
            self.tableView.isHidden = false
            self.tableView.reloadData()
        }) { (failure) in
            print(failure)
        }
    }
    private func getverifedDetails(){
        let getsearchData = CallParsingFunction()
        let userId = (UserDefaultModule().getCurrentUserID() ?? "") as String
        var listUser = ""
        if ((UserDefaultModule().getCurrentUserID() ?? "") as String != self.viewModel.reviewModel?.result.hostId ?? ""){
             listUser = "\(self.viewModel.reviewModel?.result.hostId ?? "")"
        }else{
             listUser = "\(self.viewModel.reviewModel?.result.guestId ?? "")"
        }
        getsearchData.getUserProfileDetails(user_id: userId, host_id: listUser) { response in
            if let data = response.object(forKey: "result") as? [AnyHashable : Any]{
                self.profileDataDict.removeAllObjects()
                self.profileDataDict.addEntries(from: data)
                if let verified_ = self.profileDataDict.object(forKey: "profile_verified") as? String{
                    self.isUser_Verified = verified_
                    self.tableView.reloadData()
                }
            }
        } onFailure: { error in
            print("Verified Data get error : \(error?.localizedDescription ?? "")")
        }
    }


}
extension ReviewAndPayViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 8
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if indexPath.row == 5 {
            if "\(self.viewModel.reviewModel?.result.hostId ?? "")" == "\((UserDefaultModule().getCurrentUserID() ?? "0"))" {
                if let res = self.viewModel.reviewModel?.result, res.status == "Claimed" && res.admin_claim_status == "approved" || res.status == "Cancelled" || res.admin_claim_status == "declined"  {
                    return UITableView.automaticDimension
                }else {
                    return 0
                }
            }else {
                if let res = self.viewModel.reviewModel?.result/*, res.status == "Refunded"*/  {
                    let statues = res.status == "Expired" || res.status == "Declined" || res.status == "Cancelled"
                    return statues ? UITableView.automaticDimension : 0
                }else {
                    return 0
                }
            }
            
        }else if indexPath.row == 3 {
            return 0
        }
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 4{
            let cell = tableView.dequeueReusableCell(withIdentifier: "ReviewAndPayTableViewCell") as! ReviewAndPayTableViewCell
            if let res = self.viewModel.reviewModel?.result {
                cell.loadReviewAndPayData(result: res, isFrom: self.isFromVC)
            }
            
            cell.shadowView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.statusViewAct(_:))))
            cell.cancelView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.statusViewAct(_:))))
            cell.declineView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.statusViewAct(_:))))
            cell.acceptView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.statusViewAct(_:))))
            cell.chatView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.statusViewAct(_:))))
            cell.claimView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.statusViewAct(_:))))

            return cell
        }
        else if indexPath.row == 5 || indexPath.row == 6{
            let cell = tableView.dequeueReusableCell(withIdentifier: "ChooseBookingTableViewCell") as! ChooseBookingTableViewCell
            
            if indexPath.row == 5 {
                cell.titleLabel.isUserInteractionEnabled = false
            }else {
                cell.titleLabel.tag = indexPath.row
                cell.titleLabel.isUserInteractionEnabled = true
                cell.titleLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapLabel(gesture:))))
            }
            
            if "\(self.viewModel.reviewModel?.result.hostId ?? "")" == "\((UserDefaultModule().getCurrentUserID()!))" {
                
                if let res = self.viewModel.reviewModel?.result, res.status == "Claimed" && indexPath.row == 5 && res.admin_claim_status == "approved" {
                    cell.isHidden = false
                }else if let res = self.viewModel.reviewModel?.result, res.status == "Cancelled" && indexPath.row == 5{
                    cell.isHidden = false
                }
            }else {
                if let res = self.viewModel.reviewModel?.result, res.status == "Expired" || res.status == "Cancelled" && indexPath.row == 5 {
                    cell.isHidden = false
                }
            }
            
            if let res = self.viewModel.reviewModel?.result {
                cell.loadReviewAndPayData(result: res, index: indexPath.row)
            }
            if "\(self.viewModel.reviewModel?.result.hostId ?? "")" == "\((UserDefaultModule().getCurrentUserID()!))" {
                
                if let res = self.viewModel.reviewModel?.result, res.status == "Claimed" && indexPath.row == 5 && res.admin_claim_status == "approved" {
                    cell.dateLabel.isHidden = true
                    cell.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "claimed_amount")
                    let currency = appDelegate.isGuest ? (res.currency ?? "") : (res.listCurrency ?? "")
                    cell.chooseButton.setTitle("\(currency) \(Double(res.claim_fee).removeZerosFromEnd(min: 2))", for: .normal)
                }
               else if let res = self.viewModel.reviewModel?.result, res.status == "Claimed" && indexPath.row == 5 && res.admin_claim_status == "declined" {
                    cell.dateLabel.isHidden = true
                    cell.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "claimed_amount")
                    let currency = appDelegate.isGuest ? (res.currency ?? "") : (res.listCurrency ?? "")
                    cell.chooseButton.setTitle("\(currency) \(Double(res.claim_fee).removeZerosFromEnd(min: 2))", for: .normal)
                }
                else if let res = self.viewModel.reviewModel?.result{
                    let isRefund = res.status == "Cancelled"
                    let statues = isRefund
                    if statues && indexPath.row == 5 {
                        cell.dateLabel.isHidden = true
                        cell.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "claimed_amount")
                        cell.titleLabel.text = Utility().language().value(forKey: "cancellation_fee") as? String ?? "Cancellation Fee"
                        let currency = appDelegate.isGuest ? (res.currency ?? "") : (res.listCurrency ?? "")
                        cell.chooseButton.setTitle("\(currency) \(Double(res.returnAmount).removeZerosFromEnd(min: 2))", for: .normal)
                    }
                }
            }else {
                if let res = self.viewModel.reviewModel?.result{
                    let isRefund = res.status == "Expired"
                    let statues = isRefund || res.status == "Declined" || res.status == "Cancelled"
                    if statues && indexPath.row == 5 {
                        cell.dateLabel.isHidden = true
                        cell.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "claimed_amount")
                        cell.titleLabel.text = (isRefund ? "Refunded" : "Refunded") + " Amount"
                        let currency = appDelegate.isGuest ? (res.currency ?? "") : (res.listCurrency ?? "")
                        //let currencyCode = appDelegate.isGuest ? (res.currencyCode ?? "") : (res.currencyCode ?? "")
                        // cell.chooseButton.setTitle("\(currency) \(String(format: "%.2f", (res.returnAmount)))", for: .normal)
                        cell.chooseButton.setTitle("\(currency) \(Double(res.returnAmount).removeZerosFromEnd(min: 2))", for: .normal)
                    }
                }
            }
            
            //Add gesture in Lbl
            cell.dateLabel.isUserInteractionEnabled = true
            cell.dateLabel.tag = indexPath.row
            cell.dateLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapLabel(gesture:))))
            
            cell.chooseButton.tag = indexPath.row
            cell.chooseButton.addTarget(self, action: #selector(paymentButtonAct(_:)), for: .touchUpInside)
            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "DetailListHeaderTableViewCell") as! DetailListHeaderTableViewCell
            if let res = self.viewModel.reviewModel?.result {
                cell.loadPayAndReviewView(result: res, index: indexPath.row,type:self.type, is_Verified: self.isUser_Verified)
            }
            cell.hostImageButton.addTarget(self, action: #selector(self.profileAct(_:)), for: .touchUpInside)
            cell.hostNameLabel.isUserInteractionEnabled = true
            cell.hostNameLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.profileButtonAct)))
            if !isFromPushNotification {
                if self.type == "reservation" {
                                let isoDate = self.startDate
                                let isoDate1 = self.endDate
                    
                    
                                  let dateFormatter = DateFormatter()
                                //before "time_region"
                                  //dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
                    dateFormatter.timeZone = TimeZone.current
                                 // dateFormatter.locale = Locale(identifier: "en_US_POSIX") // set locale to reliable US_POSIX
                    
                                  dateFormatter.dateFormat = "MM/dd/yyyy HH:mm"
                                  let date = dateFormatter.date(from:isoDate)!
                                let date1 = dateFormatter.date(from:isoDate1)!
                    
                                let start = date.timeIntervalSince1970
                                let end = date1.timeIntervalSince1970
                               let start1 = "\(Utility().timeStampWithDateFormat(timeStamp: "\(start)", dateFormat: "EEE, dd MMM hh:mm aa"))"
                                let end1 = "\(Utility().timeStampWithDateFormat(timeStamp: "\(end)", dateFormat: "EEE, dd MMM hh:mm aa"))"
                    
                                if indexPath.row == 1 {
                    
                                    cell.descButton.setTitle(start1, for: .normal)
                                }else if indexPath.row == 2 {
                                    cell.descButton.setTitle(end1, for: .normal)
                                }
                }
            }
           

            if indexPath.row == 3 {
                cell.isHidden = true
            }
            cell.listTitleLabel.tag = 0
            cell.hostNameLabel.tag = 1
           
            cell.listDetailLabel.isUserInteractionEnabled = true
            cell.listDetailLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.profileButtonAct)))
            let tapGesture = UITapGestureRecognizer(target: self, action: #selector(labelTapped))
            cell.listTitleLabel.addGestureRecognizer(tapGesture)


            return cell
        }
    }
    @objc func labelTapped() {
        let pageObj = DetailListViewController()
        pageObj.listID = self.viewModel.reviewModel?.result.listId ?? ""
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    @objc func tapLabel(gesture: UITapGestureRecognizer) {
        var sec = 0
        var row = 0
        if let labelView = gesture.view as? UILabel {
            sec = labelView.tag / 10
            row = labelView.tag % 10
        }
        if let cell = tableView.cellForRow(at: IndexPath(row: row, section: sec)) as? ChooseBookingTableViewCell {
            let pageObj = paymentDetailsPage()
            pageObj.viewDetails = self.viewModel.reviewModel?.result
            pageObj.modalPresentationStyle = .fullScreen
            self.present(pageObj, animated: true, completion: nil)
            
        }
    }
    
    @objc func profileAct(_ sender: UIButton) {
        let pageObj = ProfilePage()
        pageObj.isUser = false
        if "\(self.viewModel.reviewModel?.result.hostId ?? "")" == "\((UserDefaultModule().getCurrentUserID()!))" {
            pageObj.listUser = "\(self.viewModel.reviewModel?.result.guestId ?? "2")"
        }
        else {
            pageObj.listUser = "\(self.viewModel.reviewModel?.result.hostId ?? "2")"
        }
        self.navigationController?.pushViewController(pageObj, animated: true)
    }

    @objc func profileButtonAct(_ sender: UITapGestureRecognizer) {
        
        if (sender.view?.tag ?? 0) == 0 {
            let pageObj = DetailListViewController()
            pageObj.listID = self.viewModel.reviewModel?.result.listId ?? ""
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else {
            let pageObj = ProfilePage()
            pageObj.isUser = false
            if "\(self.viewModel.reviewModel?.result.hostId ?? "")" == "\((UserDefaultModule().getCurrentUserID()!))" {
                pageObj.listUser = "\(self.viewModel.reviewModel?.result.guestId ?? "2")"
            }
            else {
                pageObj.listUser = "\(self.viewModel.reviewModel?.result.hostId ?? "2")"
            }
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
    }
    @objc func statusViewAct(_ sender: UITapGestureRecognizer) {
        let tag = sender.view?.tag ?? 2
        if tag == 4 {
            if let viewController = self.navigationController?.previousViewController, viewController is ChatViewController {
                self.navigationController?.popViewController(animated: true)
            }
            else {
                let pageObj = ChatViewController()
                pageObj.id = self.id
                if "\(self.viewModel.reviewModel?.result.hostId ?? "0")" == "\((UserDefaultModule().getCurrentUserID()!))" {
                    pageObj.userName = self.viewModel.reviewModel?.result.guestName ?? ""
                    pageObj.receiverImage = self.viewModel.reviewModel?.result.guestImage ?? ""
                }
                else {
                    pageObj.userName = self.viewModel.reviewModel?.result.hostName ?? ""
                    pageObj.receiverImage = self.viewModel.reviewModel?.result.hostImage ?? ""
                }
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
        }
        else if tag == 2 {
            if let res = self.viewModel.reviewModel?.result {
                let currencyCode = res.currencyCode ?? ""
                var desc = ""
                if res.hostId != "\((UserDefaultModule().getCurrentUserID() ?? ""))" {
                   // desc = String(format: "%.2f", Double(res.grandTotal ?? "0") ?? 0)
                    desc = (Double(res.grandTotal) ?? 0.0).removeZerosFromEnd(min: 2)
                }else {
                    let commissionfee = Double(res.commissionFee ?? 0)
                    let stayfee = Double(res.stayFee ?? 0)
                    let securityfee = Double(res.securityDeposit ?? 0)
                    let total = (stayfee - commissionfee) + securityfee
                    print("total fees: \(total)")
                    //desc = String(format: "%.2f", Double(total))
                    desc = Double(total).removeZerosFromEnd(min: 2)
                }
//                var desc = String(format: "%.2f", Double(res.grandTotal ?? "0") ?? 0)
                if stripe_currency.contains(currencyCode) {
                    //desc = String(format: "%.0f", Double(res.grandTotal ?? "0") ?? 0)
                    desc = (Double(res.grandTotal) ?? 0.0).removeZerosFromEnd(min: 2)
                }
                print("descdesc \(desc)")
                let UserDetails = UserDefaultModule.shared.getLoginData()
                print("userDetails-->\(UserDetails)")
                Utility().startAnimation(viewController: self)
                self.viewModel.getXenditDetails(amount: desc, Email: UserDetails.email, user_id: "\((UserDefaultModule().getCurrentUserID()!))") { (success) in

                    if success {
                        Utility().stopAnimation(viewController: self)
                        let pageobj = StripeViewController()
                        pageobj.start_date = self.startDate
                        pageobj.end_date = self.endDate
                        pageobj.booking_time = self.booking_timing
                        pageobj.list_id = "\(self.detailsModel?.result.listId ?? 0)"
                        pageobj.id = self.id
                        pageobj.type = self.type
                        pageobj.token = (self.viewModel.paymentModel?.invoiceDetails.invoice_id)!
                        pageobj.stripe_url = (self.viewModel.paymentModel?.invoiceDetails.invoice_url)!
                        self.navigationController?.pushViewController(pageobj, animated: true)
                    }
                    else {
                        
                    }
                } onFailure: { (failure) in
                    Utility().stopAnimation(viewController: self)
                }
            }

        }
        else {
            var type = ""
            if tag == 0 {
                type = "decline"
            }
            else if tag == 1 {
                type = "accept"
            }
            else if tag == 3 {
                 if ((UserDefaultModule().getCurrentUserID() ?? "") as String == self.viewModel.reviewModel?.result.hostId ?? ""){
                     if self.acceptstatus == "Accepted"{
                         type = "decline"
                     }else{
                         type = "cancel"
                     }
                 }else{
                     type = "cancel"
                 }
                print("msdsolai",type)
                
            }
            else if tag == 5 {
                type = "claim"
            }
            
            if tag == 3{
                let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "are_you_sure_cancel_booking") as? String ?? "", preferredStyle: .alert)
                let action = UIAlertAction(title: "Yes", style: .default) { (UIAlertAction) in
                    Utility().startAnimation(viewController: self)
                    self.viewModel.Changereservestatus(user_id: "\((UserDefaultModule().getCurrentUserID()!))", id: "\(self.viewModel.reviewModel?.result.orderId ?? 0)", status: type, start_date: "\(self.viewModel.reviewModel?.result.startDate ?? 0)", end_date: "\(self.viewModel.reviewModel?.result.endDate ?? 0)", onSuccess: { (success) in
                        self.view.makeToast(self.viewModel.settingData?.result ?? "")
                        if tag == 3 {
                            type = "cancel"
                            self.acceptDelegate?.getAcceptStatus()
                            let appDelegate = UIApplication.shared.delegate as! AppDelegate
                            self.navigationController?.popViewController(animated: true)
                            appDelegate.window?.rootViewController?.view.makeToast((self.viewModel.settingData?.result ?? ""))
                        }
                        self.loadData()
                        Utility().stopAnimation(viewController: self)
                    }) { (failure) in
                        Utility().stopAnimation(viewController: self)
                    }
                }
                let action1 = UIAlertAction(title: "No", style: .cancel) { (UIAlertAction) in

                }
                alert.addAction(action)
                alert.addAction(action1)
                self.present(alert, animated: true, completion: nil)
            }else{
                if type == "decline"{
                    let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "Are you sure you want to decline this booking reservation?") as? String ?? "Are you sure you want to decline this booking reservation?", preferredStyle: .alert)
                    let action1 = UIAlertAction(title: "Yes", style: .default) { (UIAlertAction) in
                        self.Changereservestatus(type:type)
                    }
                    alert.addAction(action1)
                    let action2 = UIAlertAction(title: "No", style: .cancel) { (UIAlertAction) in
                        
                    }
                    alert.addAction(action2)
                    self.present(alert, animated: true, completion: nil)
                }  else if type == "accept" {
                    let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "Are you sure you want to accept this booking reservation?") as? String ?? "Are you sure you want to accept this booking reservation?", preferredStyle: .alert)
                    let action1 = UIAlertAction(title: "Yes", style: .default) { (UIAlertAction) in
                        self.Changereservestatus(type:type)
                    }
                    alert.addAction(action1)
                    let action2 = UIAlertAction(title: "No", style: .cancel) { (UIAlertAction) in
                        
                    }
                    alert.addAction(action2)
                    self.present(alert, animated: true, completion: nil)
                }
                else{
                    self.Changereservestatus(type:type)
                }
            }
        }
    }
    
    func Changereservestatus(type: String!){
        Utility().startAnimation(viewController: self)
        self.viewModel.Changereservestatus(user_id: "\((UserDefaultModule().getCurrentUserID()!))", id: "\(self.viewModel.reviewModel?.result.orderId ?? 0)",  status: type, start_date: "\(self.viewModel.reviewModel?.result.startDate ?? 0)", end_date: "\(self.viewModel.reviewModel?.result.endDate ?? 0)", onSuccess: { (success) in
            
            if type == "accept"{
                if self.viewModel.settingData?.type == "allow"{
                    self.view.makeToast(self.viewModel.settingData?.result ?? "")
                    self.loadData()
                    self.acceptDelegate?.getAcceptStatus()
                }else{
                    let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "already_have_book") as? String ?? "Already have a booking on selected time range", preferredStyle: .alert)
                    let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in

                    }
                    alert.addAction(action)
                    self.present(alert, animated: true, completion: nil)
                }
            }else{
                if type == "decline" && (self.viewModel.settingData?.status ?? false){
                    if self.isFromPushNotification {
                      self.appDelegate.hostTabbarSettings(0)
                    }else {
                        self.navigationController?.popViewController(animated: true)
                    }
                }
                self.view.makeToast(self.viewModel.settingData?.result ?? "")
                self.loadData()
                self.acceptDelegate?.getAcceptStatus()
            }
            Utility().stopAnimation(viewController: self)
        }) { (failure) in
            Utility().stopAnimation(viewController: self)
        }

    }
    @objc func paymentButtonAct(_ sender: UIButton) {
        if sender.tag == 6 {
            let pageObj = paymentDetailsPage()
            pageObj.viewDetails = self.viewModel.reviewModel?.result
            pageObj.modalPresentationStyle = .fullScreen
            self.present(pageObj, animated: true, completion: nil)
        }
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.row == 4 {
           
        }
    }
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if scrollView == self.tableView {
            let y = 180 - (scrollView.contentOffset.y + 180)
            let height = min(max(y, 0), 230)
            topViewHeightConst.constant = height
            if topViewHeightConst.constant <= 60 {
                self.reviewAndPayStackView.isHidden = true
                
                if topViewHeightConst.constant <= 10 {
                    self.backButton.isHidden = true
                }
                else {
                    self.backButton.isHidden = false
                }
            }
            else {
                self.reviewAndPayStackView.isHidden = false
                
            }
        }
    }
    
}
extension ReviewAndPayViewController: STPAddCardViewControllerDelegate {
    
    func addCardViewControllerDidCancel(_ addCardViewController: STPAddCardViewController) {
        // Dismiss add card view controller
        dismiss(animated: true)
    }
    
    func addCardViewController(_ addCardViewController: STPAddCardViewController, didCreateToken token: STPToken, completion: @escaping STPErrorBlock) {
        
        DispatchQueue.main.async {
            self.createPayment(token: token.tokenId)
        }
    }
    
    func addCardViewController(_ addCardViewController: STPAddCardViewController, didCreatePaymentMethod paymentMethod: STPPaymentMethod, completion: @escaping STPErrorBlock) {
        
        DispatchQueue.main.async {
            self.createPayment(token: paymentMethod.stripeId)
        }
        
    }
    fileprivate func createPayment(token: String) {
        if self.type == "reservation"{
            self.tableView.isHidden = true
            Utility().startAnimation(viewController: self)
            self.viewModel.ReserveData(user_id: (UserDefaultModule().getCurrentUserID() as String? ?? ""), list_id: "\(self.detailsModel?.result.listId ?? 0)", type: self.type, start_date: self.startDate, end_date: self.endDate, booking_timing: self.booking_timing, id: self.id , paytoken: token, onSuccess: { (success) in
                self.dismiss(animated: true, completion: nil)
                var title = ""
                if self.viewModel.settingData?.result ?? "" == "Order placed successfully." {
                    title = (Utility().language().value(forKey: "order_placed_successfully") as? String ?? "")
                }
                else {
                    title = self.viewModel.settingData?.result ?? ""
                }

                let alertController = UIAlertController(title: "Booking Successfull!", message: title, preferredStyle: .alert)
                let okButton = UIAlertAction(title: "OK", style: .default)
                {
                    (action) in
                    let appDelegate = UIApplication.shared.delegate as! AppDelegate
                    appDelegate.addingElementsToObjects()
                    appDelegate.settingRootViewControllerFunction(2)
                }
                alertController.addAction(okButton)
                self.present(alertController, animated: true, completion: nil)
                
            }, onFailure: { (failure) in
                self.navigationController?.popViewController(animated: true)
            })
        }else{
            self.tableView.isHidden = true
            Utility().startAnimation(viewController: self)
            self.viewModel.ReserveData(user_id: (UserDefaultModule().getCurrentUserID() as String? ?? ""), list_id: self.list_id, type: self.type, start_date: self.startDate, end_date: endDate, booking_timing: self.booking_timing, id: self.id , paytoken: token, onSuccess: { (success) in
                self.dismiss(animated: true, completion: nil)
                var title = ""
                if self.viewModel.settingData?.result ?? "" == "Order placed successfully." {
                    
//                    "order_placed_successfully": "Order placed successfully",
//                    "order_placed_successfully": "Commande passée avec succès",
                    title = (Utility().language().value(forKey: "order_placed_successfully") as? String ?? "")
                }
                else {
                    title = self.viewModel.settingData?.result ?? ""
                }

                let alertController = UIAlertController(title: "Booking Successfull!", message: title, preferredStyle: .alert)
                let okButton = UIAlertAction(title: "OK", style: .default)
                {
                    (action) in
                    let appDelegate = UIApplication.shared.delegate as! AppDelegate
                    appDelegate.addingElementsToObjects()
                    appDelegate.settingRootViewControllerFunction(2)
                }
                alertController.addAction(okButton)
                self.present(alertController, animated: true, completion: nil)
                
            }, onFailure: { (failure) in
                self.navigationController?.popViewController(animated: true)
            })
        }
    }
}
extension UINavigationController {
    var previousViewController: UIViewController? {
        return viewControllers.count > 1 ? viewControllers[viewControllers.count - 2] : nil
    }
}

protocol GetStatusUpdate: AnyObject{
    func getAcceptStatus()
}




