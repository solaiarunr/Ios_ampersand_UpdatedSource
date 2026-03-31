//
//  FilterDetailsViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class FilterDetailsViewController: UIViewController {

    @IBOutlet weak var locationButton: UIButton!
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var location1Button: UIButton!
    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var searchButton: UIButton!
    @IBOutlet weak var shadowView: UIView!
    
    @IBOutlet weak var nostackView: UIStackView!
    
    @IBOutlet weak var headerLbl: UILabel!
    
    
    @IBOutlet weak var bottomlabel: UILabel!
    
    var viewModel = FilterViewModel()
    var filterData = [ExploreListing]()
    var filterStruct = FilterData()
    
    var offset = 0
    var limit = 10
    var isFound = true
    var viewtype = ""
    var selectedTitle = ""
    var noFilter = 0
    var filterCount = 0
    var dateFilter = ""
    var refreshControl = UIRefreshControl()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        Utility().startAnimation(viewController: self)
        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        self.configUI()
    }
    
    func configUI() {
         self.searchButton.setImage(#imageLiteral(resourceName: "left_arrow_black"), for: .normal)
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            searchButton.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
        }
        self.nostackView.isHidden = true
        self.headerLbl.config(color: UIColor(named: "primary_text") ?? .white, font: headerFont, align: .center, text: "sorry_find_matches")
        self.bottomlabel.config(color: UIColor(named: "primary_text") ?? .white, font: smallFont, align: .center, text: "more_search_range")
         self.searchButton.tintColor = UIColor(named: "primary_text") ?? .white
         self.location1Button.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .leading, title: "try_toronto")
        self.searchButton.addTarget(self, action: #selector(self.backBtnAct(_:)), for: .touchUpInside)
        self.location1Button.addTarget(self, action: #selector(self.searchButonAct(_:)), for: .touchUpInside)
        if viewtype == "search" {
            self.location1Button.setTitle(self.selectedTitle, for: .normal)
        }else {
            self.location1Button.setTitle("Search an item to borrow", for: .normal)
        }
        

        self.tableView.register(UINib(nibName: "ExploreFilterTableViewCell", bundle: nil), forCellReuseIdentifier: "ExploreFilterTableViewCell")
        self.tableView.register(UINib(nibName: "FilterDetailsTableViewCell", bundle: nil), forCellReuseIdentifier: "FilterDetailsTableViewCell")
        self.tableView.register(UINib(nibName: "ExploreHeaderCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "ExploreHeaderCell")
        self.tableView.register(UINib(nibName: "SavedHeaderTableViewCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "SavedHeaderTableViewCell")
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: UIControl.Event.valueChanged)

        self.tableView.estimatedSectionHeaderHeight = 75
        self.tableView.sectionHeaderHeight = UITableView.automaticDimension
        self.isFound = true
        self.offset = 0
        self.filterData.removeAll()
        self.shadowForView()
        self.loadData()
    }
    func shadowForView() {
        shadowView.layer.cornerRadius = 3
        shadowView.layer.shadowColor = (UIColor(named: "fifth_text") ?? .white).cgColor
        shadowView.layer.shadowOffset = CGSize(width: 0.0, height: 0.0)
        shadowView.layer.shadowRadius = 3
        shadowView.layer.shadowOpacity = 0.3
    }
    @objc func refresh(_ sender:AnyObject) {
        self.isFound = true
        self.offset = 0
        self.filterData.removeAll()
        self.loadData()
    }
    func loadData() {
        
        if self.filterData.count == 0 {
            self.tableView.isHidden = true
        }
        print("filterStruct --> \(filterStruct)")
        self.viewModel.getFilterData(filterStuct: filterStruct, offset: "\(offset)", limit: "\(limit)", onSuccess: { (success) in
            self.tableView.isHidden = false
            if self.viewModel.filterData?.status == false {
                self.isFound = false
                if self.offset == 0 {
                    self.nostackView.isHidden = false
                }
                print("self.filterData:0:\(self.filterData)")

                self.tableView.reloadData()
            }
            else {
                if self.viewModel.filterData?.result != nil {
                    self.nostackView.isHidden = true
                    self.noFilter = self.viewModel.filterData!.resultCount
                    if self.offset == 0 {
                        self.filterData.removeAll()
                    }
                    self.filterData += self.viewModel.filterData!.result
                }
                print("self.filterData:1:\(self.filterData)")
                self.tableView.reloadData()
            }
            self.refreshControl.endRefreshing()
            Utility().stopAnimation(viewController: self)
        }) { (failure) in
            print(failure)
            Utility().stopAnimation(viewController: self)
        }
        self.tableView.reloadData()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        
    }
    
    @IBAction func locationButtonAct(_ sender: UIButton) {
        let pageObj = ListMapViewController()
        pageObj.filterStruct = self.filterStruct
        self.parent?.navigationController?.pushViewController(pageObj, animated: true)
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
extension FilterDetailsViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return 1
        }
        else {
            return self.filterData.count
        }
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        if section == 0 {
            return 0.5
        }
        else {
            return 0
        }
    }
    
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        if section == 0 {
            let customView = UIView(frame: CGRect(x: 0, y: 0, width: tableView.frame.width, height: 0.5))
            customView.backgroundColor = UIColor(named: "divider") ?? .white
            return customView
        }
        else {
            return nil
        }
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
            return 0
        }
        else {
            return UITableView.automaticDimension
        }
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 0 {
            return nil
        }else {
            let cell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "SavedHeaderTableViewCell") as! SavedHeaderTableViewCell
            cell.headerLabel.isHidden = true
            cell.descLabel.isHidden = true
            cell.exploreButton.isHidden = true
            if self.filterData.count > 0 {
                cell.headerLabel.text = "\(self.noFilter) " + (Utility().language().value(forKey: "listingsleftforthissearch") as? String ?? "")
            }else {
                cell.headerLabel.text =  (Utility().language().value(forKey: "no_listings_yet") as? String ?? "")
            }
            cell.headerLabel.font = titleFont
            return cell
        }
    }
    
    @objc func searchButonAct(_ sender: UIButton) {
        let pageObj = SearchViewController()
        pageObj.filterStruct = self.filterStruct
        pageObj.delegate = self
        pageObj.currentString = self.selectedTitle
        self.parent?.navigationController?.pushViewController(pageObj, animated: true)
    }
    
    @objc func backBtnAct(_ sender: UIButton) {
        self.willMove(toParent: nil)
        self.view.removeFromSuperview()
        self.removeFromParent()
    }
    
    @objc func filterButtonAct(_ sender: UIButton) {
//        if sender.tag == 0 {
            let pageObj = FilterViewController()
            pageObj.filterDetailVC = self
            pageObj.filterStruct = self.filterStruct
            self.parent?.navigationController?.pushViewController(pageObj, animated: true)
//        }
//        else {
//            let pageObj = DatePickerViewController()
//            pageObj.delegate = self
//            pageObj.filterStruct = self.filterStruct
//            pageObj.isFormBooking = 2
//            self.navigationController?.pushViewController(pageObj, animated: true)
//        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.section == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ExploreFilterTableViewCell") as! ExploreFilterTableViewCell
            print("cdkbcdb:\(self.filterCount)")
            cell.filterCount = self.filterCount

            cell.delegate = self
            cell.loadData(filterStruct: self.filterStruct)
            
            /*
            cell.filterButton.addTarget(self, action: #selector(self.filterButtonAct(_:)), for: .touchUpInside)
            
            cell.categoryFilterButton.addTarget(self, action: #selector(self.filterButtonAct(_:)), for: .touchUpInside)
            cell.priceFilterButton.addTarget(self, action: #selector(self.filterButtonAct(_:)), for: .touchUpInside)
            cell.locationFilterButton.addTarget(self, action: #selector(self.filterButtonAct(_:)), for: .touchUpInside)
            cell.dateFilterButton.addTarget(self, action: #selector(self.filterButtonAct(_:)), for: .touchUpInside)
            cell.dateFilterButton.isHidden = true
            
            
            if self.filterStruct.startandenddates != "" {
                cell.dateFilterButton.isHidden = false
                cell.dateFilterButton.backgroundColor = UIColor(named: "AppColor") ?? .white
                cell.dateFilterButton.setTitleColor(UIColor(named: "White") ?? .white, for: .normal)
                cell.dateFilterButton.setTitle(self.filterStruct.startandenddates, for: .normal)
            }else {
                cell.dateFilterButton.isHidden = true
            }
            if self.filterStruct.category_type?.count != 0 {
                cell.categoryFilterButton.isHidden = false
                cell.categoryFilterButton.backgroundColor = UIColor(named: "AppColor") ?? .white
                cell.categoryFilterButton.setTitleColor(UIColor(named: "White") ?? .white, for: .normal)
                cell.categoryFilterButton.setTitle(self.filterStruct.category_name?[indexPath.row], for: .normal)
            }else {
                cell.categoryFilterButton.isHidden = true
            }
            if self.filterStruct.price_range != "" {
                cell.priceFilterButton.isHidden = false
                cell.priceFilterButton.backgroundColor = UIColor(named: "AppColor") ?? .white
                cell.priceFilterButton.setTitleColor(UIColor(named: "White") ?? .white, for: .normal)
                cell.priceFilterButton.setTitle(self.filterStruct.price_range, for: .normal)
            }else {
                cell.priceFilterButton.isHidden = true
            }
            if self.filterStruct.location != "" {
                cell.locationFilterButton.isHidden = false
                cell.locationFilterButton.backgroundColor = UIColor(named: "AppColor") ?? .white
                cell.locationFilterButton.setTitleColor(UIColor(named: "White") ?? .white, for: .normal)
                cell.locationFilterButton.setTitle(self.filterStruct.location, for: .normal)
            }else {
                cell.locationFilterButton.isHidden = true
            }
            var title = Utility().language().value(forKey: "filter") as? String
            cell.filterButton.backgroundColor = UIColor(named: "ClearColor") ?? .white
            cell.filterButton.setTitleColor(UIColor(named: "AppColor") ?? .white, for: .normal)
            print("self.filterCount:\(self.filterCount)")
            if self.filterCount > 0 {
                cell.filterButton.backgroundColor = UIColor(named: "AppColor") ?? .white
                cell.filterButton.setTitleColor(UIColor(named: "White") ?? .white, for: .normal)
                title = Utility().language().value(forKey: "all_filters") as? String
                title = "\(title ?? "") - \(self.filterCount)"
            }else {
                if self.filterStruct.category_type?.count != 0 || self.filterStruct.location != "" {
                    var count = 0
                    if self.filterStruct.category_type?.count != 0 {
                        count += self.filterStruct.category_type?.count ?? 0
                    }else {
                        count += 1
                    }
                    cell.filterButton.backgroundColor = UIColor(named: "AppColor") ?? .white
                    cell.filterButton.setTitleColor(UIColor(named: "White") ?? .white, for: .normal)
                    title = Utility().language().value(forKey: "all_filters") as? String
                    title = "\(title ?? "") - \(count)"
                }
            }
            cell.filterButton.setTitle(title, for: .normal)
            */
            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "FilterDetailsTableViewCell") as! FilterDetailsTableViewCell
            if self.filterData.count > indexPath.row {
                cell.loadRecentData(self.filterData[indexPath.row])
                cell.likeButton.tag = Int(self.filterData[indexPath.row].listId) ?? 0

                cell.likeButton.addTarget(self, action: #selector(self.likeButtonAct(_:)), for: .touchUpInside)
            }
            if indexPath.row == (self.filterData.count - 1) && self.isFound == true && self.filterData.count >= 10 {
                self.offset = self.filterData.count
                self.loadData()
            }
            return cell
        }
    }
    @objc func likeButtonAct(_ sender: UIButton) {
        if UserDefaultModule().getCurrentUserID() != nil {
        let pageObj = SavedDetailsViewController()
        pageObj.isEdit = false
        pageObj.listID = "\(sender.tag)"
        self.navigationController?.pushViewController(pageObj, animated: true)
        } else {
            let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil) as SigninFrontPage
            vc.viewControllerType = "push"
            navigationController?.pushViewController(vc, animated: true)
        }
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if self.filterData.count > indexPath.row {
            let pageObj = DetailListViewController()
            pageObj.listID = self.filterData[indexPath.row].listId ?? ""
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
    }
}
extension FilterDetailsViewController {
    func updateFilterData(_ filterVal: FilterData, count: Int) {
        Utility().startAnimation(viewController: self)
        print("filterVal:\(filterVal.category_name.count) \(filterVal.category_name)")
        self.viewtype = ""
        self.selectedTitle = ""
        self.location1Button.setTitle(self.selectedTitle, for: .normal)
        
        self.filterCount = count
        self.filterStruct = filterVal
        self.tableView.reloadData()
        self.filterData.removeAll()
        self.offset = 0
        self.loadData()
    }
}
extension FilterDetailsViewController: datePickerDelegate, searchFilterDelegate {
    func clearFilterData() {
        
    }
    
    func datePickerAct(_ startDate: Date, _ endDate: Date) {
        
    }
    
    func AvailableBlockAct(_ selectedDate: [CalendarBlockModel], calenderModel: CalendarResultModel) {
        
    }
    
    func reviewAndPayData(startDate: String, endDate: String, type: String, bookingTime: String, viewModel: ViewDetailsModel?, guestCount: Int) {
        
    }
    
    func filterViewData(_ filterStruct: FilterData, dateFilter: String){
        
        self.navigationController?.popViewController(animated: false)
        Utility().startAnimation(viewController: self)
        self.dateFilter = dateFilter
        self.filterStruct = filterStruct
        self.isFound = true
        self.offset = 0
        self.filterData.removeAll()
        self.loadData()
    }
    func searchFilterAct(filterStruct: FilterData, title: String) {
        
        self.navigationController?.popViewController(animated: false)
        print("title:\(title)")
        Utility().startAnimation(viewController: self)
        self.filterStruct = filterStruct
        self.selectedTitle = title
        print("title_selectedTitle:\(self.selectedTitle)")
        self.location1Button.setTitle(selectedTitle, for: .normal)
        self.isFound = true
        self.offset = 0
        self.filterData.removeAll()
        self.loadData()
    }
}

extension FilterDetailsViewController : didTapof{
    func didAct(){
        let pageObj = FilterViewController()
        pageObj.filterDetailVC = self
        pageObj.filterStruct = self.filterStruct
        self.parent?.navigationController?.pushViewController(pageObj, animated: true)
    }
}
