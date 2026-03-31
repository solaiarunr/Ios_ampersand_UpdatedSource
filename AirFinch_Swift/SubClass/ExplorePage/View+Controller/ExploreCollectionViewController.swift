
import UIKit
import MagazineLayout

class ExploreCollectionViewController: UIViewController, datePickerDelegate {
    
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var searchButton: UIButton!
    @IBOutlet weak var locationButton: UIButton!
    @IBOutlet weak var shadowView: UIView!
    
    @IBOutlet weak var categoryCollectionView: UICollectionView!
    @IBOutlet weak var stackView: UIStackView!
    
    var viewModel = ExploreViewModel()
    var adminviewModel = SettingViewModel()
    let layout = MagazineLayout()
    var searchArr = [listnameModel]()
    var collectionViewTitle = ["","recent_searches","recently_viewed","Traverse_world","popular_destinations","featured","home_around_world1","invite_friends"]
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
    
        Utility().startAnimation(viewController: self)
    }
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        self.configUI()
    }
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
    }
    func configUI() {
        self.view.addSubview(indicatorView)
        self.searchButton.setImage(#imageLiteral(resourceName: "searchicon"), for: .normal)
        self.searchButton.tintColor = UIColor(named: "primary_text") ?? .white
        self.locationButton.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .leading, title: "try_toronto")
        self.searchArr = UserDefaultModule.shared.getLocationSearch()
        self.shadowForView()
        self.collectionView.collectionViewLayout = layout
//        self.categoryCollectionView.collectionViewLayout = layout
        self.collectionView.register(UINib(nibName: "ListCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ListCollectionViewCell")
        self.collectionView.register(UINib(nibName: "ExploreListCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ExploreListCollectionViewCell")
        self.collectionView.register(UINib(nibName: "PopularCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "PopularCollectionViewCell")
        self.categoryCollectionView.register(UINib(nibName: "CategoryMainCell", bundle: nil), forCellWithReuseIdentifier: "CategoryMainCell")
        self.collectionView.register(UINib(nibName: "BannerCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "BannerCollectionViewCell")
        self.collectionView.register(UINib(nibName: "ExploreFooterCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ExploreFooterCollectionViewCell")
        self.collectionView.register(UINib(nibName: "PopularListCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "PopularListCollectionViewCell")
        self.collectionView.register(UINib(nibName: "ExploreHeaderCollectionViewCell", bundle: nil), forSupplementaryViewOfKind: MagazineLayout.SupplementaryViewKind.sectionHeader, withReuseIdentifier: "ExploreHeaderCollectionViewCell")
        self.categoryCollectionView.register(UINib(nibName: "ExploreHeaderCollectionViewCell", bundle: nil), forSupplementaryViewOfKind: MagazineLayout.SupplementaryViewKind.sectionHeader, withReuseIdentifier: "ExploreHeaderCollectionViewCell")
        self.stackView.setCustomSpacing(0, after: self.categoryCollectionView)
        self.loadData()
        self.getAdminApi()
        self.welcomeAlert()
    }
    
    func welcomeAlert(){
        if UserDefaultModule().getCurrentUserID() != nil{
            if UserDefaultModule.shared.getNewSignup() == "true"{
                let alertController = UIAlertController(title: "Thank you for signing up!"/*"Ampersand: Rent & Share"*/, message: Utility().language().value(forKey: "welcome_alert") as? String ?? "Thank you for registering on Ampersand: Rend & Share. We've sent you the activation link on your registered email ID. Please check your spam folder if you can't locate the email.", preferredStyle: .alert)
                let okAction = UIAlertAction(title: "OK", style: UIAlertAction.Style.default) {
                    UIAlertAction in
                    UserDefaultModule.shared.setNewSignup(value: "false")
                }
                alertController.addAction(okAction)
                self.present(alertController, animated: true, completion: nil)
            }else{
                
            }
        }else{
            UserDefaultModule.shared.setNewSignup(value: "false")
        }
    }
    
    func shadowForView() {
        shadowView.layer.cornerRadius = 3
        shadowView.layer.shadowColor = (UIColor(named: "fifth_text") ?? .white).cgColor
        shadowView.layer.shadowOffset = CGSize(width: 0.0, height: 0.0)
        shadowView.layer.shadowRadius = 3
        shadowView.layer.shadowOpacity = 0.3
    }
    @objc func getAdminApi() {
        self.adminviewModel.adminlistingproperties(onSuccess: { (success) in
            self.collectionView.reloadData()
            self.categoryCollectionView.reloadData()
        }, onFailure: { (failure) in
        })
    }
    func loadData() {
        self.viewModel.getHomeData(user_id: (UserDefaultModule().getCurrentUserID() ?? "" as NSString) as String, onSuccess: { (success) in
            
            if self.viewModel.exploreData?.result != nil {
                UserDefaultModule.shared.setEmailVerifyStatus(isVerified: self.viewModel.exploreData?.result.emailVerified ?? false)
            }
            self.collectionView.reloadData()
            self.categoryCollectionView.reloadData()
            DispatchQueue.main.async {
                self.collectionView.reloadData()
                self.categoryCollectionView.reloadData()
                if self.viewModel.exploreData?.result != nil {
                    self.collectionView.scrollToItem(at: IndexPath(item: 0, section: 0), at: .top, animated: false)

                }
            }
            Utility().stopAnimation(viewController: self)
         }) { (failure) in
             Utility().stopAnimation(viewController: self)
         }
     }
    
    @IBAction func searchButtonAct(_ sender: UIButton) {
        let pageObj = SearchViewController()
    
        pageObj.delegate = self
        pageObj.currentString = ""
        self.navigationController?.pushViewController(pageObj, animated: true)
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
extension ExploreCollectionViewController: UICollectionViewDelegateMagazineLayout,UICollectionViewDelegateFlowLayout {
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        
            let cellSize = CGSize(width: self.categoryCollectionView.frame.width, height: self.categoryCollectionView.frame.height)
            return cellSize
            
            
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, visibilityModeForHeaderInSectionAtIndex index: Int) -> MagazineLayoutHeaderVisibilityMode {
        
        if collectionView != categoryCollectionView {
            if #available(iOS 13.0, *) {
                
                if index == 0 || (self.collectionViewTitle[index] == "recent_searches" && self.searchArr.count == 0) || (self.collectionViewTitle[index] == "recently_viewed" && (self.viewModel.exploreData?.result.recentView.count ?? 0) == 0) || (self.collectionViewTitle[index] == "popular_destinations" && (self.viewModel.exploreData?.result.popularDestination.count) == 0) || (self.collectionViewTitle[index] == "featured" && (self.viewModel.exploreData?.result.featuredListingCount) == 0) || (self.collectionViewTitle[index] == "Traverse_world" && (self.viewModel.exploreData?.result.popularListing.count) == 0) {
                    return .hidden
                }
                else {
                    let heightMode = MagazineLayoutHeaderHeightMode.static(height: 60)
                    return .visible(heightMode: heightMode, pinToVisibleBounds: false)
                }
            }
            else {
                return .hidden
            }
        }else {
            return .hidden
        }

        
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, visibilityModeForFooterInSectionAtIndex index: Int) -> MagazineLayoutFooterVisibilityMode {
        return .hidden
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeModeForItemAt indexPath: IndexPath) -> MagazineLayoutItemSizeMode {
        var widthMode = MagazineLayoutItemWidthMode.halfWidth
        var heightMode = MagazineLayoutItemHeightMode.dynamic
        
        if collectionView == categoryCollectionView {
            widthMode = MagazineLayoutItemWidthMode.fullWidth(respectsHorizontalInsets: true)
        }else {
            if indexPath.section == 0 || self.collectionViewTitle[indexPath.section] == "invite_friends"{
                widthMode = MagazineLayoutItemWidthMode.fullWidth(respectsHorizontalInsets: true)
            }
            if self.collectionViewTitle[indexPath.section] == "invite_friends"{
                widthMode = MagazineLayoutItemWidthMode.fullWidth(respectsHorizontalInsets: true)
                heightMode = MagazineLayoutItemHeightMode.static(height: 280)
            }
            if self.collectionViewTitle[indexPath.section] == "popular_destinations" && (self.viewModel.exploreData?.result.popularDestination.count) != 0 {
                widthMode = MagazineLayoutItemWidthMode.fullWidth(respectsHorizontalInsets: true)
                heightMode = MagazineLayoutItemHeightMode.static(height: 230)
            }
            if let res = self.viewModel.exploreData?.result {
                if self.collectionViewTitle[indexPath.section] == "Traverse_world" && res.popularListing.count != 0 {
                    if indexPath.row == (res.popularListing.count) {
                        widthMode = MagazineLayoutItemWidthMode.fullWidth(respectsHorizontalInsets: true)
                    }
                }
                if self.collectionViewTitle[indexPath.section] == "featured" && (self.viewModel.exploreData?.result.featuredListingCount) != 0 {
                    if indexPath.row == (res.featuredListing.count) {
                        widthMode = MagazineLayoutItemWidthMode.fullWidth(respectsHorizontalInsets: true)
                    }
                }
                if self.collectionViewTitle[indexPath.section] == "home_around_world1"{
                    if indexPath.row == (res.recentlyAdded.count) {
                        widthMode = MagazineLayoutItemWidthMode.fullWidth(respectsHorizontalInsets: true)
                    }
                }
            }
            
        }
        return MagazineLayoutItemSizeMode(widthMode: widthMode, heightMode: heightMode)
       
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, visibilityModeForBackgroundInSectionAtIndex index: Int) -> MagazineLayoutBackgroundVisibilityMode {
        return .hidden
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, horizontalSpacingForItemsInSectionAtIndex index: Int) -> CGFloat {
        return  10
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, verticalSpacingForElementsInSectionAtIndex index: Int) -> CGFloat {
        return  20
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetsForSectionAtIndex index: Int) -> UIEdgeInsets {
        if self.collectionViewTitle[index] == "recent_searches" && self.searchArr.count == 0 {
            return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
        }
        return UIEdgeInsets(top: 5, left: 0, bottom: 0, right: 0)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, insetsForItemsInSectionAtIndex index: Int) -> UIEdgeInsets {
        return UIEdgeInsets(top: 0, left: 0, bottom: 0, right: 0)
    }
}
extension ExploreCollectionViewController: UICollectionViewDelegate, UICollectionViewDataSource {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        if collectionView == categoryCollectionView {
            return 1
        }else {
            if let res = self.viewModel.exploreData?.result {
                if self.collectionViewTitle[section] == "recent_searches" {
                    if self.searchArr.count > 4 {
                        return 4
                    }
                    return self.searchArr.count
                }
                if self.collectionViewTitle[section] == "recently_viewed" {
                    return res.recentView.count
                }
                else if self.collectionViewTitle[section] == "Traverse_world" {
                    if (Int(res.popularListingCount)) > 4 {
                        return 5
                    }
                    else {
                        return res.popularListing.count
                    }
                }
                else if self.collectionViewTitle[section] == "featured" {
                    if Int(res.featuredListingCount) > 4 {
                        return 5
                    }
                    else {
                        return res.featuredListing.count
                    }
                }
                else if self.collectionViewTitle[section] == "home_around_world1" {
                    if Int(res.recentListingCount) > 4 {
                        return 5
                    }
                    else {
                        return res.recentlyAdded.count
                    }
                }
                else if section == 0 || self.collectionViewTitle[section] == "invite_friends"  || self.collectionViewTitle[section] == "popular_destinations" && res.popularDestination.count != 0 {
                    return 1
                }
            }
            return 0
        }
        
    }
    
    func collectionView(_ collectionView: UICollectionView, viewForSupplementaryElementOfKind kind: String, at indexPath: IndexPath) -> UICollectionReusableView {
        let cell = collectionView.dequeueReusableSupplementaryView(ofKind: MagazineLayout.SupplementaryViewKind.sectionHeader, withReuseIdentifier: "ExploreHeaderCollectionViewCell", for: indexPath) as! ExploreHeaderCollectionViewCell
        
        if collectionView != categoryCollectionView {
            
            
            
            if kind == MagazineLayout.SupplementaryViewKind.sectionHeader {
                if self.collectionViewTitle[indexPath.section] == "recent_searches" && self.searchArr.count == 0 {
                    cell.titleLabel.text = ""
                }
                else if self.collectionViewTitle[indexPath.section] == "recently_viewed" && (self.viewModel.exploreData?.result.recentView.count ?? 0) == 0 {
                    cell.titleLabel.text = ""
                }
                else if self.collectionViewTitle[indexPath.section] == "Traverse_world" && (self.viewModel.exploreData?.result.popularListing.count ?? 0) == 0 {
                    cell.titleLabel.text = ""
                }
                else {
                    cell.titleLabel.text = Utility().language().value(forKey: collectionViewTitle[indexPath.section]) as? String
                }
            }
            else {
                cell.titleLabel.text = ""
            }
        }
        
        return cell
    }
    
    func numberOfSections(in collectionView: UICollectionView) -> Int {
        
        if collectionView == categoryCollectionView {
            return 1
        }else {
            if self.viewModel.exploreData?.result == nil {
                return 0
            }
            return 8
        }
        
    }
    @objc func dateButtonAct(_ sender: UIButton) {
        let pageObj = DatePickerViewController()
        pageObj.delegate = self
        pageObj.isFormBooking = 2
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        if collectionView == categoryCollectionView {
            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "CategoryMainCell", for: indexPath) as! CategoryMainCell
            cell.configUI()
            cell.delegate = self
            cell.adminListData = self.adminviewModel.adminListData
            
            return cell
        }else {
            if self.collectionViewTitle[indexPath.section] == "recent_searches" {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PopularListCollectionViewCell", for: indexPath) as! PopularListCollectionViewCell
                
                if searchArr.count > 0  {
                    cell.loadSearchData(searchArr[indexPath.row])
                }
                return cell
            }
            else if self.collectionViewTitle[indexPath.section] == "popular_destinations"  {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PopularCollectionViewCell", for: indexPath) as! PopularCollectionViewCell
                cell.delegate = self
                if let res = self.viewModel.exploreData?.result {
                    cell.loadData(res.popularDestination)
                }
                return cell
            }
            else if self.collectionViewTitle[indexPath.section] == "invite_friends" {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ListCollectionViewCell", for: indexPath) as! ListCollectionViewCell
                cell.loadInviteData()
                return cell
            }
            else if indexPath.section == 0 {
                let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "BannerCollectionViewCell", for: indexPath) as! BannerCollectionViewCell
                if let res = self.viewModel.exploreData?.result {
                    cell.loadData(res.banner[indexPath.row])
                }
                return cell
            }
            else {
                if let res = self.viewModel.exploreData?.result {
                    if self.collectionViewTitle[indexPath.section] == "recently_viewed" {
                        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ExploreListCollectionViewCell", for: indexPath) as! ExploreListCollectionViewCell
                        cell.loadRecentData(res.recentView[indexPath.row])
                        cell.likeButton.tag = Int(res.recentView[indexPath.row].listId) ?? 0

                        cell.likeButton.addTarget(self, action: #selector(self.likeButtonAct(_:)), for: .touchUpInside)

                        return cell
                    }
                    else if self.collectionViewTitle[indexPath.section] == "Traverse_world" {
                        if indexPath.row == res.popularListing.count && (Int(res.popularListingCount ?? 0)) > 4 {
                            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ExploreFooterCollectionViewCell", for: indexPath) as! ExploreFooterCollectionViewCell
                            cell.showAllButton.tag = indexPath.section
                            cell.showAllButton.addTarget(self, action: #selector(self.showAllButtonAct(_:)), for: .touchUpInside)

                            cell.loadData("\(res.popularListingCount ?? 0)")
                            return cell
                        }
                        else {
                            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ExploreListCollectionViewCell", for: indexPath) as! ExploreListCollectionViewCell
                            cell.loadRecentData(res.popularListing[indexPath.row])
                            cell.likeButton.tag = Int(res.popularListing[indexPath.row].listId) ?? 0

                            cell.likeButton.addTarget(self, action: #selector(self.likeButtonAct(_:)), for: .touchUpInside)
                            return cell
                        }
                    }
                    else if self.collectionViewTitle[indexPath.section] == "featured" {
                        if indexPath.row == res.featuredListing.count && (res.featuredListingCount ?? 0) > 4 {
                            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ExploreFooterCollectionViewCell", for: indexPath) as! ExploreFooterCollectionViewCell
                            cell.showAllButton.tag = indexPath.section
                            cell.showAllButton.addTarget(self, action: #selector(self.showAllButtonAct(_:)), for: .touchUpInside)

                            cell.loadData("\(res.featuredListingCount ?? 0)")
                            return cell
                        }
                        else {
                            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ExploreListCollectionViewCell", for: indexPath) as! ExploreListCollectionViewCell
                            cell.loadRecentData(res.featuredListing[indexPath.row])
                            cell.likeButton.tag = Int(res.featuredListing[indexPath.row].listId) ?? 0

                            cell.likeButton.addTarget(self, action: #selector(self.likeButtonAct(_:)), for: .touchUpInside)

                            return cell
                        }
                    }
                    else {
                        if indexPath.row == res.recentlyAdded.count && (res.recentListingCount ?? 0) > 4 {
                            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ExploreFooterCollectionViewCell", for: indexPath) as! ExploreFooterCollectionViewCell
                            cell.loadData("\(res.recentListingCount ?? 0)")
                            cell.showAllButton.tag = indexPath.section
                            cell.showAllButton.addTarget(self, action: #selector(self.showAllButtonAct(_:)), for: .touchUpInside)
                            return cell
                        }
                        else {
                            let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ExploreListCollectionViewCell", for: indexPath) as! ExploreListCollectionViewCell
                            cell.loadRecentData(res.recentlyAdded[indexPath.row])
                            cell.likeButton.tag = Int(res.recentlyAdded[indexPath.row].listId) ?? 0
                            cell.likeButton.addTarget(self, action: #selector(self.likeButtonAct(_:)), for: .touchUpInside)

                            return cell
                        }
                        
                    }
                }
                else {
                    let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ExploreListCollectionViewCell", for: indexPath) as! ExploreListCollectionViewCell
                    cell.likeButton.addTarget(self, action: #selector(self.likeButtonAct(_:)), for: .touchUpInside)

                    return cell
                }
            }
        }
        
    }
    @objc func likeButtonAct(_ sender: UIButton) {
        if UserDefaultModule().getCurrentUserID() != nil {
        let pageObj = SavedDetailsViewController()
        pageObj.isEdit = false
        pageObj.listID = "\(sender.tag)"
        self.navigationController?.pushViewController(pageObj, animated: true)
        } else {
            let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil)
            vc.viewControllerType = "push"
            navigationController?.pushViewController(vc, animated: true)
        }
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if collectionView == categoryCollectionView {
            
        }else {
            if self.collectionViewTitle[indexPath.section] == "recent_searches" {
                 let pageObj = FilterDetailsViewController()
                 pageObj.selectedTitle = self.searchArr[indexPath.row].name
                 pageObj.filterStruct = FilterData(user_id: "\((UserDefaultModule().getCurrentUserID() ?? ""))", search_key: "search", searchtype: "search", list_name:self.searchArr[indexPath.row].name, list_id:self.searchArr[indexPath.row].id)
                 addChild(pageObj)
                 pageObj.view.frame = self.view.bounds
                 view.addSubview(pageObj.view)
                 pageObj.didMove(toParent: self)
             }
             else if self.collectionViewTitle[indexPath.section] == "recently_viewed"  {
                 let pageObj = DetailListViewController()
                 pageObj.listID = self.viewModel.exploreData?.result.recentView[indexPath.row].listId ?? ""
                 self.navigationController?.pushViewController(pageObj, animated: true)
             }
             else if self.collectionViewTitle[indexPath.section] == "Traverse_world" {
                 let pageObj = DetailListViewController()
                 pageObj.listID = self.viewModel.exploreData?.result.popularListing[indexPath.row].listId ?? ""
                 self.navigationController?.pushViewController(pageObj, animated: true)
             }
             else if self.collectionViewTitle[indexPath.section] == "featured" {
                 let pageObj = DetailListViewController()
                 pageObj.listID = self.viewModel.exploreData?.result.featuredListing[indexPath.row].listId ?? ""
                 self.navigationController?.pushViewController(pageObj, animated: true)
             }
             else if self.collectionViewTitle[indexPath.section] == "home_around_world1" {
                 let pageObj = DetailListViewController()
                 pageObj.listID = self.viewModel.exploreData?.result.recentlyAdded[indexPath.row].listId ?? ""
                 self.navigationController?.pushViewController(pageObj, animated: true)
             }
             else if self.collectionViewTitle[indexPath.section] == "invite_friends" {
                 let pageObj = InviteFriends()
                 self.navigationController?.pushViewController(pageObj, animated: true)
             }
        }
       

    }
    func scrollViewDidEndDecelerating(_ scrollView: UIScrollView) {
        for cell in collectionView.visibleCells {
            let indexPath = collectionView.indexPath(for: cell)
            if indexPath?.section != 0 {
                self.dividerView.isHidden = true
            }
        }
    }
    @objc func showAllButtonAct(_ sender: UIButton) {
        let pageObj = FilterDetailsViewController()
        var searchtype = ""
        print("listId: \(sender.tag)")
        if sender.tag == 3 {
            searchtype = "traverse"
        }
        else if sender.tag == 5 {
            searchtype = "featured"
        }
        else if sender.tag == 6 {
            searchtype = "recent"
        }
        pageObj.filterStruct = FilterData(user_id: (UserDefaultModule().getCurrentUserID() ?? "") as String, search_key: "search", searchtype: searchtype)
        pageObj.selectedTitle = Utility().language().value(forKey: collectionViewTitle[sender.tag]) as? String ?? ""
        addChild(pageObj)
        pageObj.view.frame = self.view.bounds
        view.addSubview(pageObj.view)
        pageObj.didMove(toParent: self)
    }
}
extension ExploreCollectionViewController: popularDestinationDelegate {
    func cellTaped(_ indexPath: IndexPath) {
        let pageObj = FilterDetailsViewController()
        if let res = self.viewModel.exploreData?.result {
            pageObj.selectedTitle = res.popularDestination[indexPath.row].countryName
            pageObj.filterStruct = FilterData(user_id: (UserDefaultModule().getCurrentUserID() ?? "") as String, search_key: res.popularDestination[indexPath.row].countryName, searchtype:"search", country_id: "")
        }
        addChild(pageObj)
        pageObj.view.frame = self.view.bounds
        view.addSubview(pageObj.view)
        pageObj.didMove(toParent: self)
    }
}
extension ExploreCollectionViewController: searchFilterDelegate, categoryDelegate {
    func clearFilterData() {
        
    }
    func datePickerAct(_ startDate: Date, _ endDate: Date) {
        
    }
    
    func AvailableBlockAct(_ selectedDate: [CalendarBlockModel], calenderModel: CalendarResultModel) {
        
    }
    
    func reviewAndPayData(startDate: String, endDate: String, type: String, bookingTime: String, viewModel: ViewDetailsModel?, guestCount: Int) {
    }
    
    func searchFilterAct(filterStruct: FilterData, title: String) {
        self.navigationController?.popViewController(animated: false)
        let pageObj = FilterDetailsViewController()
        pageObj.selectedTitle = title
        pageObj.viewtype = "search"
        pageObj.filterStruct = filterStruct
        addChild(pageObj)
        pageObj.view.frame = self.view.bounds
        view.addSubview(pageObj.view)
        pageObj.didMove(toParent: self)
    }
    
    func filterViewData(_ filterStruct: FilterData, dateFilter: String){
        self.navigationController?.popViewController(animated: false)
        let pageObj = FilterDetailsViewController()
        pageObj.selectedTitle = Utility().language().value(forKey: "try_toronto") as? String ?? ""
        pageObj.dateFilter = dateFilter
        pageObj.filterStruct = filterStruct
        addChild(pageObj)
        pageObj.view.frame = self.view.bounds
        view.addSubview(pageObj.view)
        pageObj.didMove(toParent: self)
    }
    
    func categoryAct(filterStruct: FilterData, title: [String]) {
        let pageObj = FilterDetailsViewController()
        pageObj.filterCount = 1
        pageObj.selectedTitle = Utility().language().value(forKey: "try_toronto") as? String ?? ""
        pageObj.filterStruct = FilterData(user_id: "\((UserDefaultModule().getCurrentUserID() ?? ""))", search_key: "search", searchtype: "search", category_type: filterStruct.category_type ?? [String](),category_name: title)
        addChild(pageObj)
        pageObj.view.frame = self.view.bounds
        view.addSubview(pageObj.view)
        pageObj.didMove(toParent: self)
    }
}
