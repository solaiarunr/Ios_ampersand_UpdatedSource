//
//  CalenderViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 13/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class CalenderViewController: UIViewController {

    //MARK:-Outlets
    @IBOutlet weak var scrollView: UIScrollView!
//    @IBOutlet weak var tableViewHeightConst: NSLayoutConstraint!
    @IBOutlet weak var wholeStackView: UIStackView!
    @IBOutlet weak var monthsLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var exploreButton: UIButton!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var titlecallenderLabel: UILabel!
    @IBOutlet weak var noStackView: UIStackView!
    
    //MARK:-Variables
    var viewModel = TripsViewModel()
    var offset = 0
    var limit = 10
    var isFound = true
    var refreshControl = UIRefreshControl()
    var reservationData = [ReservationResultModel]()
    var currencyCode = ""
    var currency_symbol = ""    
    let dateFormatter = DateFormatter()
    var dateCount = 30
    var calendar: Calendar {
        return Utility.calendar
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        Utility().startAnimation(viewController: self)
        self.wholeStackView.isHidden = true
        self.configUI()
                // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        
    }
    override func updateViewConstraints() {
        super.updateViewConstraints()
    }
    func configUI() {
        self.tableView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: 140, right: 0)
        self.titleLabel.config(color: UIColor(named: "primary_text") ?? .white, font: boldLargeFont, align: .left, text: "calender")
        self.monthsLabel.config(color: UIColor(named: "third_text") ?? .white, font: regular14, align: .left, text: "")
        self.noStackView.isHidden = true
        self.titleLabel.text = self.titleLabel.text?.capitalized
        self.navigationController?.isNavigationBarHidden = true
        self.tableView.register(UINib(nibName: "TripsTableViewCell", bundle: nil), forCellReuseIdentifier: "TripsTableViewCell")
        self.collectionView.register(UINib(nibName: "CalendarCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "CalendarCollectionViewCell")
        self.tableView.register(UINib(nibName: "SavedHeaderTableViewCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "SavedHeaderTableViewCell")
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: UIControl.Event.valueChanged)
        //refreshControl.tintColor = UIColor(named: "accent") ?? .black

        self.titlecallenderLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "no_listing_added_yet")
        self.descLabel.config(color: UIColor(named: "gray_color") ?? .white, font: fontRegular16, align: .left, text: "no_listing_desc")
        self.exploreButton.config(color: UIColor(named: "accent") ?? .white, font: regularFont, align: .center, title: "list_your_space")
        self.exploreButton.setBorder(color: UIColor(named: "accent") ?? .white)
        //self.scrollView.addSubview(refreshControl)
        
        if #available(iOS 10.0, *) {
            tableView.refreshControl = refreshControl
        } else {
            tableView.addSubview(refreshControl)
        }
        self.reservationData.removeAll()
        self.offset = 0
        self.isFound = true
        self.loadCalendarData()
        self.dateCount = calendar.range(of: .day, in: .month, for: Date())!.count
        self.monthsLabel.text = dateFormatter.monthSymbols[calendar.component(.month, from: Date()) - 1]
        self.tableView.estimatedSectionHeaderHeight = 65
        self.tableView.sectionHeaderHeight = UITableView.automaticDimension
//        self.tableViewHeightConst.constant = self.tableView.contentSize.height

    }
    @objc func refresh(_ sender:AnyObject) {
        self.isFound = true
        self.offset = 0
        self.reservationData.removeAll()
        self.loadCalendarData()
    }
    
    func loadCalendarData() {
        self.viewModel.getCalenderData(user_id: "\((UserDefaultModule().getCurrentUserID()!))", onSuccess: { (success) in
            self.currencyCode = self.viewModel.calendarModel?.currencyCode ?? ""
            self.currency_symbol = self.viewModel.calendarModel?.currency ?? ""
            
            if self.viewModel.calendarModel?.result.count == 0 {
                self.noStackView.isHidden = false
                self.collectionView.isHidden = true
                self.monthsLabel.isHidden = true
            }else {
                self.noStackView.isHidden = true
                self.collectionView.isHidden = false
                self.monthsLabel.isHidden = false
            }
            self.loadData()
        }) { (failure) in
            
        }
    }
    
    func loadData() {
        self.viewModel.getReservationData(user_id: "\((UserDefaultModule().getCurrentUserID()!))", offset: "\(offset)", limit: "\(limit)", recent: "0", onSuccess: { (success) in
            if !(self.viewModel.reservationModel?.status ?? false) {
                self.isFound = false
                
            }
            else {
                if self.viewModel.reservationModel?.result != nil {
                    self.reservationData += self.viewModel.reservationModel!.result
                }
            }
            if self.offset == 0 {
                if self.viewModel.reservationModel?.result.count == 0 {
                    //self.noStackView.isHidden = false
                }else {
                   // self.noStackView.isHidden = true
                }
            }else {
               // self.noStackView.isHidden = true
            }
            self.refreshControl.endRefreshing()
            Utility().stopAnimation(viewController: self)
            self.wholeStackView.isHidden = false
            self.tableView.reloadData()
            
//            self.tableViewHeightConst.constant = self.tableView.contentSize.height
//            self.tableView.layoutIfNeeded()
            self.collectionView.reloadData()
            if self.reservationData.count == 0 {
//                self.collectionView.isHidden = true
//                self.tableView.isHidden = true
                if (self.viewModel.calendarModel?.result.count ?? 0) == 0 {
                    self.monthsLabel.text = Utility().language().value(forKey: "calendar_desc") as? String ?? "calendar_desc"
                    self.monthsLabel.textColor = UIColor(named: "primary_text") ?? .white
                    self.monthsLabel.numberOfLines = 0
                }
            }

        }) { (failure) in
            Utility().stopAnimation(viewController: self)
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
    
    @IBAction func exploreButtonAct(_ sender: UIButton) {
        let pageNaviObj = AddListFirstPage()
        CreateListModel.resetCurrentUser()
        self.navigationController?.pushViewController(pageNaviObj, animated: true)
    }

}
extension CalenderViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.viewModel.calendarModel?.result.count ?? 0
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: self.view.frame.width / 2.5, height: 150)
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CalendarCollectionViewCell", for: indexPath) as! CalendarCollectionViewCell
        if let calenderData = self.viewModel.calendarModel?.result {
            cell.loadData(calenderData[indexPath.row])
        }
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let pageObj = DatePickerViewController()
        pageObj.delegate = self
        pageObj.isFormBooking = 3
        if let calenderModel = self.viewModel.calendarModel?.result {
            pageObj.calenderModel = calenderModel[indexPath.row]
        }
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
}
extension CalenderViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.reservationData.count
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if self.reservationData.count == 0 && (self.viewModel.calendarModel?.result.count ?? 0) == 0 {
            return 0
        }else if (self.viewModel.calendarModel?.result.count ?? 0) > 0 {
            return UITableView.automaticDimension
        }
        return 65
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if self.reservationData.count == 0 && (self.viewModel.calendarModel?.result.count ?? 0) == 0 {
            return nil
        }else {
            let cell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "SavedHeaderTableViewCell") as! SavedHeaderTableViewCell
            if (self.reservationData.count ) > 0 {
                cell.headerLabel.isHidden = false
                cell.descLabel.isHidden = true
                cell.exploreButton.isHidden = true
                cell.headerLabel.text = (Utility().language().value(forKey: "booking") as? String ?? "booking").capitalized
            }else {
                if (self.viewModel.calendarModel?.result.count ?? 0) > 0 {
                    cell.headerLabel.isHidden = true
                    cell.descLabel.isHidden = false
                    cell.descLabel.numberOfLines = 2
                    cell.exploreButton.isHidden = true
                    cell.descLabel.text = Utility().language().value(forKey: "upcoming_booking") as? String ?? "upcoming_booking"
                }
            }
            return cell
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TripsTableViewCell") as! TripsTableViewCell
        if self.reservationData.count > indexPath.row {
            cell.loadReservationData(self.reservationData[indexPath.row])
        }
        if indexPath.row == (self.reservationData.count - 1) && self.isFound == true && self.reservationData.count >= 10{
            self.offset = self.reservationData.count
            self.loadData()
        }
        cell.claimButton.tag = indexPath.row
        cell.claimButton.addTarget(self, action: #selector(claimButtonAct(_:)), for: .touchUpInside)
        return cell
    }
    
    @objc func claimButtonAct(_ sender: UIButton) {
        let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "Are_you_sure_want_to_make_a_claim") as? String ?? "Are_you_sure_want_to_make_a_claim", preferredStyle: .alert)
        let action1 = UIAlertAction(title: "OK", style: .default) { (UIAlertAction) in
            let cell = self.tableView.dequeueReusableCell(withIdentifier: "TripsTableViewCell") as! TripsTableViewCell
            let viewModel = ReviewAndPayViewModel()
            Utility().startAnimation(viewController: self)
            viewModel.Changereservestatus(user_id: "\((UserDefaultModule().getCurrentUserID()!))", id: "\(self.reservationData[sender.tag].orderId ?? 0)",  status: "claim", onSuccess: { (success) in
                self.view.makeToast(Utility().language().value(forKey: "claim_request_successfully") as? String ?? "Claim requested successfully")
                
                //new Changes
                self.reservationData[sender.tag].status = "Claimed"
                self.reservationData[sender.tag].admin_claim_status = "requested"
                self.reservationData[sender.tag].enableClaim = false
                print("self.reservationData_status\(self.reservationData[sender.tag].status ?? "we found error")")
                
                cell.statusLabel.text = Utility().language().value(forKey: "claim_request") as? String ?? "Claim Requested"
                cell.claimStackView.isHidden = true
                self.tableView.reloadData()
                
                /*
                 self.loadData()
                 */
                Utility().stopAnimation(viewController: self)
            }) { (failure) in
                Utility().stopAnimation(viewController: self)
            }
        }
        let action2 = UIAlertAction(title: "Cancel", style: .cancel) { (UIAlertAction) in
        }
        alert.addAction(action1)
        alert.addAction(action2)
        self.present(alert, animated: true, completion: nil)
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let pageObj = ReviewAndPayViewController()
        pageObj.list_id = "\(self.reservationData[indexPath.row].listId ?? 0)"
        pageObj.id = "\(self.reservationData[indexPath.row].id ?? 0)"
        pageObj.type = "inquiry"
        pageObj.order_id = "\(self.reservationData[indexPath.row].orderId ?? 0)"
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
}
extension CalenderViewController: datePickerDelegate {
    func clearFilterData() {
        
    }
    
    func datePickerAct(_ startDate: Date, _ endDate: Date) {
        
    }
    
    func reviewAndPayData(startDate: String, endDate: String, type: String, bookingTime: String, viewModel: ViewDetailsModel?, guestCount: Int) {
        
    }
    
    func filterViewData(_ filterStruct: FilterData, dateFilter: String) {
        
    }
    
    func AvailableBlockAct(_ selectedDate: [CalendarBlockModel], calenderModel: CalendarResultModel) {
        self.navigationController?.popViewController(animated: false)
        
        let pageObj = CalendarSubViewController()
        pageObj.calenderArr = selectedDate
        pageObj.calenderModel = calenderModel
        pageObj.currency_code = self.currencyCode
        pageObj.currency_symbol = self.currency_symbol
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
}
