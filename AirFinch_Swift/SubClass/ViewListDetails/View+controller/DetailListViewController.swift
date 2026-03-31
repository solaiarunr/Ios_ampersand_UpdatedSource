
import UIKit
import ImageSlideshow

class DetailListViewController: UIViewController {

    @IBOutlet weak var topView: UIView!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var shadowView: UIImageView!
    @IBOutlet weak var backButton: UIButton!
    @IBOutlet weak var shareButton: UIButton!
    @IBOutlet weak var likeButton: UIButton!
    @IBOutlet weak var topViewHeightConst: NSLayoutConstraint!
    var slideshowTransitioningDelegate: ZoomAnimatedTransitioningDelegate? = nil

    var listID = "2"
    var timr = Timer()
    var w:CGFloat = 0.0
    var viewModel = viewDetailsViewModel()
    var viewModel1 = TripsViewModel()
    var isPreview = false
    var verifyEmail = false
    
    var valueTemp = false
    
    var isUser_Verified = String()
    var profileDataDict = NSMutableDictionary()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        Utility().startAnimation(viewController: self)
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.customUI()
        self.configAutoscrollTimer()
    }
    override func viewWillDisappear(_ animated: Bool) {
        self.deconfigAutoscrollTimer()
    }
    func configAutoscrollTimer()
    {
        timr=Timer.scheduledTimer(timeInterval: 4, target: self, selector: #selector(self.scrollAutomatically), userInfo: nil, repeats: true)
    }
    func deconfigAutoscrollTimer()
    {
        timr.invalidate()
    }
    func customUI() {
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            self.backButton.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
        }
        self.navigationController?.isNavigationBarHidden = true
        self.view.addSubview(indicatorView)
        tableView.contentInset = UIEdgeInsets(top: 250, left: 0, bottom: 0, right: 0)
        tableView.estimatedRowHeight = 50
        tableView.rowHeight = UITableView.automaticDimension
        self.collectionView.register(UINib(nibName: "DetailImageCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "DetailImageCollectionViewCell")
        self.tableView.register(UINib(nibName: "SimilarListingCell", bundle: nil), forCellReuseIdentifier: "SimilarListingCell")
        self.tableView.register(UINib(nibName: "DetailListHeaderTableViewCell", bundle: nil), forCellReuseIdentifier: "DetailListHeaderTableViewCell")
        self.tableView.register(UINib(nibName: "RoomAndBedsTableViewCell", bundle: nil), forCellReuseIdentifier: "RoomAndBedsTableViewCell")
        self.tableView.register(UINib(nibName: "DetailVideoTableViewCell", bundle: nil), forCellReuseIdentifier: "DetailVideoTableViewCell")
        self.tableView.register(UINib(nibName: "ReviewCell", bundle: nil), forCellReuseIdentifier: "ReviewCell")
        self.tableView.register(UINib(nibName: "DetailsFooterTableViewCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "DetailsFooterTableViewCell")
        self.loadData()
        
    }
    
    func loadCalendarData() {
        self.viewModel1.getCalenderData(user_id: "\(self.viewModel.detailsModel?.result.hostId ?? 0)", onSuccess: { (success) in
            
        }) { (failure) in
            
        }
    }
    func loadData(){
        
        self.viewModel.viewList(user_id: (UserDefaultModule().getCurrentUserID() ?? "") as String, list_id: self.listID, onSuccess: { (success) in
            if self.viewModel.detailsModel?.result != nil {
                self.getverifedDetails()
                DispatchQueue.main.asyncAfter(deadline: .now()+1){
                    self.loadCalendarData()
                }
                self.collectionView.reloadData()
                self.tableView.reloadData()
            }
            Utility().stopAnimation(viewController: self)
            self.updateData()
        }) { (failure) in
            Utility().stopAnimation(viewController: self)
            print(failure)
        }
    }
    private func getverifedDetails(){
        let getsearchData = CallParsingFunction()
        let userId = (UserDefaultModule().getCurrentUserID() ?? "") as String
        let listUser = "\(self.viewModel.detailsModel?.result.hostId ?? 0)"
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
    func updateData() {
        if "\(self.viewModel.detailsModel?.result.hostId ?? 0)" == (UserDefaultModule().getCurrentUserID() ?? "") as String {
            self.likeButton.isHidden = true
        }
        else {
            self.likeButton.isHidden = false
            if self.viewModel.detailsModel?.result.liked == "yes"
            {
               // self.likeButton.setImage(#imageLiteral(resourceName: "heart_filled"), for: .normal)
                self.likeButton.setImage(#imageLiteral(resourceName: "HomeLike"), for: .normal)
            }
            else {
                //self.likeButton.setImage(#imageLiteral(resourceName: "heart_active"), for: .normal)
                self.likeButton.setImage(#imageLiteral(resourceName: "like"), for: .normal)
               
            }
        }
        
    }
    @IBAction func shareButtonAct(_ sender: UIButton) {
//        if UserDefaultModule().getCurrentUserID() != nil {
        let textToShare = [(self.viewModel.detailsModel?.result.productUrl ?? "")]
        let activityViewController = UIActivityViewController(activityItems: textToShare, applicationActivities: nil)
        activityViewController.popoverPresentationController?.sourceView = self.view // so that iPads won't crash
        self.present(activityViewController, animated: true, completion: nil)
//        }else{
//                let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil) as! SigninFrontPage
//                vc.viewControllerType = "push"
//                navigationController?.pushViewController(vc, animated: true)
//        }
    }
    
    @IBAction func likeButtonAct(_ sender: UIButton) {
        if UserDefaultModule().getCurrentUserID() != nil {
        let pageObj = SavedDetailsViewController()
        pageObj.isEdit = false
        pageObj.listID = "\(self.viewModel.detailsModel?.result.listId ?? 0)"
        self.navigationController?.pushViewController(pageObj, animated: true)
        } else {
            let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil) as! SigninFrontPage
            vc.viewControllerType = "push"
            navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func backButtonAct(_ sender: UIButton) {
        if isPreview == false {
            self.navigationController?.popViewController(animated: true)
        }
        else {
            let appDelegate = UIApplication.shared.delegate as! AppDelegate
            appDelegate.settingHostTabBar()
            appDelegate.hostTabbarSettings(2)
        }
    }
}

extension DetailListViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return (self.viewModel.detailsModel?.result.listPhotos.count ?? 0)
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: self.view.frame.width, height: 250)//self.collectionView.bounds.height)
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "DetailImageCollectionViewCell", for: indexPath) as! DetailImageCollectionViewCell
        cell.loadData(list: self.viewModel.detailsModel?.result.listPhotos[indexPath.row])
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let fullScreenController = FullScreenSlideshowViewController()
        if let imageArr = self.viewModel.detailsModel?.result.listPhotos {
            var imageSource = [SDWebImageSource]()
            for img in imageArr {
                imageSource.append(SDWebImageSource(urlString: img.imageUrl, placeholder: #imageLiteral(resourceName: "placeholder"))!)
            }
            fullScreenController.backgroundColor = UIColor.white
            fullScreenController.closeButton.setImage(#imageLiteral(resourceName: "cancel"), for: .normal)
            fullScreenController.closeButton.imageEdgeInsets = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
            fullScreenController.closeButton.tintColor = .black
            fullScreenController.inputs = imageSource
            fullScreenController.initialPage = indexPath.row
            if let cell = tableView.cellForRow(at: indexPath), let imageView = cell.imageView {
                slideshowTransitioningDelegate = ZoomAnimatedTransitioningDelegate(imageView: imageView, slideshowController: fullScreenController)
                fullScreenController.transitioningDelegate = slideshowTransitioningDelegate
            }
            
            fullScreenController.slideshow.currentPageChanged = { [weak self] page in
                if let cell = collectionView.cellForItem(at: indexPath) as? DetailImageCollectionViewCell, let imageView = cell.listImageView{
                    self?.slideshowTransitioningDelegate?.referenceImageView = imageView
                }
            }
            present(fullScreenController, animated: true, completion: nil)
        }
    }
    @objc func scrollAutomatically(_ timer1: Timer) {
        for cell in self.collectionView.visibleCells {
            let indexPath: IndexPath? = collectionView.indexPath(for: cell)
            if ((indexPath?.row)!  < (self.viewModel.detailsModel?.result.listPhotos.count ?? 0) - 1){
                let indexPath1: IndexPath?
                indexPath1 = IndexPath.init(row: (indexPath?.row)! + 1, section: (indexPath?.section)!)
                collectionView.scrollToItem(at: indexPath1!, at: .right, animated: true)
            }
            else{
                let indexPath1: IndexPath?
                indexPath1 = IndexPath.init(row: 0, section: (indexPath?.section)!)
                collectionView.scrollToItem(at: indexPath1!, at: .left, animated: true)
            }
            
        }
    }
}

extension DetailListViewController: UITableViewDelegate, UITableViewDataSource, RoomAndBedDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 19
    }
    func tableView(_ tableView: UITableView, heightForFooterInSection section: Int) -> CGFloat {
        return 75
    }
    func tableView(_ tableView: UITableView, viewForFooterInSection section: Int) -> UIView? {
        
        let cell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "DetailsFooterTableViewCell") as! DetailsFooterTableViewCell

        cell.instantButton.addTarget(self, action: #selector(self.instanceButtonAct(_:)), for: .touchUpInside)
        cell.detailsModel = self.viewModel.detailsModel
        cell.loadPriceData()
        return cell
    }
    @objc func instanceButtonAct(_ sender: UIButton) {
        if UserDefaultModule().getCurrentUserID() != nil {
        let pageObj = DatePickerViewController()
        pageObj.type = "reservation"
        pageObj.isFormBooking = 0
        if let calenderModel = self.viewModel1.calendarModel?.result {
            for i in 0...calenderModel.count - 1 {
                if self.viewModel.detailsModel?.result.listId == calenderModel[i].listId {
                    pageObj.calenderModel = calenderModel[i]
                }
            }
        }
        pageObj.delegate = self
        pageObj.detailsModel = self.viewModel.detailsModel
        self.navigationController?.pushViewController(pageObj, animated: true)
        } else {
            let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil) as SigninFrontPage
            vc.viewControllerType = "push"
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if let viewModel = self.viewModel.detailsModel?.result {
            if indexPath.row == 5 ||  indexPath.row == 1 {
                if indexPath.row == 1 {
                    return 0
                }
                return 0
            }
            else if indexPath.row == 9 {
                if (Int(viewModel.totalReviews ?? "0") ?? 0) > 0 {
                    return UITableView.automaticDimension
                }
                return 0
            }
            else if indexPath.row == 6 || indexPath.row == 11 {
                if (indexPath.row == 11 && viewModel.videoUrl == "") {
                    return 0
                }
                return 250
            }
            else {
                if indexPath.row == 10 && viewModel.homeRules == "" {
                    return 0
                }
                if indexPath.row == 2 {
                    return UITableView.automaticDimension
                }
                else if indexPath.row == 3 && (viewModel.minimumStay == 0 || viewModel.durationType == "perhour") {
                    return 0
                }
                else if indexPath.row == 4 && (viewModel.maximumStay == 0 || viewModel.durationType == "perhour") {
                    return 0
                }
                else if indexPath.row == 17 && "\(viewModel.hostId ?? 0)" == (UserDefaultModule().getCurrentUserID() ?? "") as String {
                    return 0
                }
                else if indexPath.row == 18 {
                    if viewModel.similarListing.count == 0 {
                        return 0
                    }
                    else {
                        return (self.view.frame.width - 20)
                    }
                }
                if (indexPath.row == 7 || indexPath.row == 8) && viewModel.nightAvailabletime == "" {
                    return 0
                }
                else if indexPath.row == 13 && "\(viewModel.hostId ?? 0)" == (UserDefaultModule().getCurrentUserID() ?? "") as String {
                    return 0
                }else if indexPath.row == 15 && "\(viewModel.hostId ?? 0)" == (UserDefaultModule().getCurrentUserID() ?? "") as String {
                    return 0
                }
                return UITableView.automaticDimension
            }
        }
        else {
            return 0
        }
    }

    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        
        if indexPath.row == 1 || indexPath.row == 5 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "RoomAndBedsTableViewCell") as! RoomAndBedsTableViewCell
            if indexPath.row == 1 {
                cell.isHidden = true
            }else {
                cell.isHidden = true
            }
            if let result = self.viewModel.detailsModel?.result {
                cell.loadData(result: result, index: indexPath.row)
            }
            cell.delegate = self
            return cell
        }
        else if indexPath.row == 9 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ReviewCell") as! ReviewCell
            if (Int(self.viewModel.detailsModel?.result.totalReviews ?? "0") ?? 0) <= 0 {
                cell.isHidden = true
            }
            else {
                if let result = self.viewModel.detailsModel?.result {
                    cell.loadData(result.review, result: result)
                }
            }
            cell.readallReviewButton.addTarget(self, action: #selector(self.reviewAct(_:)), for: .touchUpInside)
            cell.reviewProfileButton.addTarget(self, action: #selector(self.ReviewProfileAct(_:)), for: .touchUpInside)
            return cell
        }
        else if indexPath.row == 6 || indexPath.row == 11 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "DetailVideoTableViewCell") as! DetailVideoTableViewCell
            if let result = self.viewModel.detailsModel?.result {
                if (indexPath.row == 11 && result.videoUrl == "") {
                    cell.isHidden = true
                }
                else {
                    cell.loadData(result: result, index: indexPath.row)
                }
            }
            return cell
        }
        else if indexPath.row == 18 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "SimilarListingCell") as! SimilarListingCell
            cell.delegate = self
            cell.likedelegate = self
            if let viewModel = self.viewModel.detailsModel?.result {
                cell.configSimularData(tag: indexPath.row, resultData: viewModel.similarListing)
            }
            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "DetailListHeaderTableViewCell") as! DetailListHeaderTableViewCell
            cell.hostNameLabel.isUserInteractionEnabled = true
            cell.hostNameLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapLabel(gesture:))))

            if let viewModel = self.viewModel.detailsModel?.result {
                if (indexPath.row == 10 && viewModel.homeRules == "") {
                    cell.isHidden = true
                }
                else if indexPath.row == 17 && "\(viewModel.hostId ?? 0)" == (UserDefaultModule().getCurrentUserID() ?? "") as String {
                    cell.isHidden = true
                }
                else if indexPath.row == 13 && "\(viewModel.hostId ?? 0)" == (UserDefaultModule().getCurrentUserID() ?? "") as String {
                    cell.isHidden = true
                }else if indexPath.row == 15 && "\(viewModel.hostId ?? 0)" == (UserDefaultModule().getCurrentUserID() ?? "") as String {
                    cell.isHidden = true
                }
                else {
                    if let result = self.viewModel.detailsModel?.result {
                        cell.valueTemp = self.valueTemp
                        
                        if self.valueTemp == false{
                            cell.readMoreButton.config(color: UIColor(named: "accent") ?? .white, font: regular17, align: .left, title: "read_more")
                        }else{
                            cell.readMoreButton.config(color: UIColor(named: "accent") ?? .white, font: regular17, align: .left, title: "read_less")
                        }
                        cell.loadData(result: result, index: indexPath.row, is_Verified: self.isUser_Verified)
                    }
                }
            }
            if indexPath.row == 2 {
                cell.readMoreButton.addTarget(self, action: #selector(self.readMoreButtonAct(_:)), for: .touchUpInside)
            }
            cell.hostImageButton.addTarget(self, action: #selector(self.profileButtonAct(_:)), for: .touchUpInside)
            cell.descButton.tag = indexPath.row
            cell.descButton.addTarget(self, action: #selector(descButtonAct(_:)), for: .touchUpInside)
            return cell
        }
    }
    @objc func tapLabel(gesture: UITapGestureRecognizer) {
        if let cell = tableView.cellForRow(at: IndexPath(row: 0, section: 0)) as? DetailListHeaderTableViewCell {
            let text = (cell.hostNameLabel.text)!
            let nameRange = (text as NSString).range(of: self.viewModel.detailsModel?.result.hostName ?? "")
            if gesture.didTapAttributedTextInLabel(label: cell.hostNameLabel, inRange: nameRange) {

            }else {
                print("Tapped none")
            }
            DispatchQueue.main.async {
                let pageObj = ProfilePage()
                if "\(self.viewModel.detailsModel?.result.hostId ?? 0)" != "\((UserDefaultModule().getCurrentUserID() ?? ""))" {
                    pageObj.isUser = false
                    pageObj.listUser = "\(self.viewModel.detailsModel?.result.hostId ?? 0)"
                }
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
        }
    }
    @objc func profileButtonAct(_ sender: UIButton) {
        let pageObj = ProfilePage()
        if "\(self.viewModel.detailsModel?.result.hostId ?? 0)" != "\((UserDefaultModule().getCurrentUserID() ?? ""))" {
            pageObj.isUser = false
            pageObj.listUser = "\(self.viewModel.detailsModel?.result.hostId ?? 0)"

        }
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    @objc func readMoreButtonAct(_ sender: UIButton) {
        print("sender.tag:\(sender.tag) self.valueTemp:\(self.valueTemp)")
        if self.valueTemp == false{
            self.valueTemp = true
           // sender.setTitle(Utility().language().value(forKey: "read_less") as? String, for: .normal)
            self.tableView.reloadData()
            
            /*
            let indexPath = IndexPath(item: 2, section: 0)
            self.tableView.reloadRows(at: [indexPath], with: .none)
            */
        }
        else {
            self.valueTemp = false
          //  sender.setTitle(Utility().language().value(forKey: "read_more") as? String, for: .normal)
            self.tableView.reloadData()
            /*
            let indexPath = IndexPath(item: 2, section: 0)
            self.tableView.reloadRows(at: [indexPath], with: .none)
            */
        }
    }
    @objc func descButtonAct(_ sender: UIButton) {
        
        if sender.tag == 14 || sender.tag == 12 || sender.tag == 10{
            let pageObj = DetailListSubViewController()
            if sender.tag == 14 {
                pageObj.type = "safety_features"
            }
            else if sender.tag == 12 {
                pageObj.type = "cancellation"
            }
            else if sender.tag == 10 {
                pageObj.type = "house_rules"
            }
            pageObj.detailsModel = self.viewModel.detailsModel
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else if sender.tag == 13 {
            if UserDefaultModule().getCurrentUserID() != nil {
            let pageObj = DatePickerViewController()
            pageObj.isFormBooking = 0
                if let calenderModel = self.viewModel1.calendarModel?.result {
                    for i in 0...calenderModel.count - 1 {
                        if self.viewModel.detailsModel?.result.listId == calenderModel[i].listId {
                            pageObj.calenderModel = calenderModel[i]
                        }
                    }
                  
                }
            pageObj.type = "reservation"
            pageObj.delegate = self
            pageObj.detailsModel = self.viewModel.detailsModel
            self.navigationController?.pushViewController(pageObj, animated: true)
            } else {
                let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil) as SigninFrontPage
                vc.viewControllerType = "push"
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
        else if sender.tag == 15 {
            if UserDefaultModule().getCurrentUserID() != nil {
            let pageObj = DatePickerViewController()
            pageObj.isFormBooking = 0
                if let calenderModel = self.viewModel1.calendarModel?.result {
                    for i in 0...calenderModel.count - 1 {
                        if self.viewModel.detailsModel?.result.listId == calenderModel[i].listId {
                            pageObj.calenderModel = calenderModel[i]
                        }
                    }
                  
                }
            pageObj.type = "inquiry"
            pageObj.delegate = self
            pageObj.detailsModel = self.viewModel.detailsModel
            self.navigationController?.pushViewController(pageObj, animated: true)
            } else {
                let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil) as SigninFrontPage
                vc.viewControllerType = "push"
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
        else if sender.tag == 17 {
            if UserDefaultModule().getCurrentUserID() != nil {
            let reportModel = ReportViewModel()
            
            if (self.viewModel.detailsModel?.result.reportId ?? "") != "" {
                Utility().startAnimation(viewController: self)
                reportModel.setReportList(user_id: "\((UserDefaultModule().getCurrentUserID()!))", list_id: "\(self.viewModel.detailsModel?.result.listId ?? 0)", report_id: "\(self.viewModel.detailsModel?.result.reportId ?? "")", onSuccess: { (success) in
                    self.loadData()
                    self.view.makeToast(reportModel.resultModel?.result ?? "")
                    Utility().stopAnimation(viewController: self)
                }) { (failure) in
                    
                }
            }
            else {
                let pageObj = ReportViewController()
                pageObj.listID = self.viewModel.detailsModel?.result.listId ?? 0
                pageObj.isFromUser = false
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
            }else {
                let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil) as SigninFrontPage
                vc.viewControllerType = "push"
                self.navigationController?.pushViewController(vc, animated: true)
            }
        }
    }
    func listButtonAct(_ value: String)
    {
        let pageObj = DetailListSubViewController()
        pageObj.type = value
        pageObj.detailsModel = self.viewModel.detailsModel
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    @objc func reviewAct(_ sender: UIButton) {
        let vc = ReviewPage()
        vc.posted_user_name = (self.viewModel.detailsModel?.result.hostName ?? "")
        vc.reviewCount = (self.viewModel.detailsModel?.result.totalReviews ?? "0")
        vc.listId = (self.viewModel.detailsModel?.result.listId ?? 0)
        vc.userID = UserDefaultModule().getCurrentUserID()! as String
        vc.ratingVal = Double(self.viewModel.detailsModel?.result.averageRating ?? "0") ?? Double(0)
        self.navigationController?.pushViewController(vc, animated: true)
    }
    //MARK:-ReviewprofilePageAction
    @objc func ReviewProfileAct(_ sender: UIButton) {
        let pageObj = ProfilePage()
        if "\(self.viewModel.detailsModel?.result.hostId ?? 0)" != "\((UserDefaultModule().getCurrentUserID() ?? ""))" {
            pageObj.isUser = false
            pageObj.listUser = "\(self.viewModel.detailsModel?.result.review.reviewerId ?? 0)"

        }
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
        if scrollView == self.tableView {
            let y = 250 - (scrollView.contentOffset.y + 250)
            let height = min(max(y, 0), 300)
            topViewHeightConst.constant = height
            if topViewHeightConst.constant <= 60 {
                self.collectionView.isHidden = true
                
                self.backButton.tintColor = UIColor(named: "TitleColor")
                self.shareButton.tintColor = UIColor(named: "TitleColor")
                
                /*
                if self.viewModel.detailsModel?.result.liked == "yes"{
                    self.likeButton.tintColor = UIColor(named: "primary_dark") ?? .white
                }else
                    self.likeButton.tintColor = UIColor(named: "TitleColor")
                }
                */
                if topViewHeightConst.constant <= 5 {
                    self.topView.isHidden = true
                }
                else {
                    self.topView.isHidden = false
                }
            }else {
                self.topView.isHidden = false
                self.collectionView.isHidden = false
                self.backButton.tintColor = UIColor(named: "White")
                self.shareButton.tintColor = UIColor(named: "White")
                /*
                self.likeButton.tintColor = UIColor(named: "White")
                */
            }
        }
    }
}
extension DetailListViewController: datePickerDelegate {
    func clearFilterData() {
    
    }
    
    func datePickerAct(_ startDate: Date, _ endDate: Date) {
        
    }
    
    func AvailableBlockAct(_ selectedDate: [CalendarBlockModel], calenderModel: CalendarResultModel) {
        
    }
    
    func filterViewData(_ filterStruct: FilterData, dateFilter: String) {
        
    }
    
    func reviewAndPayData(startDate: String, endDate: String, type: String, bookingTime: String, viewModel: ViewDetailsModel?, guestCount: Int) {
        self.navigationController?.popViewController(animated: false)
        if type == "reservation" {
            let pageObj = ReviewAndPayViewController()
            pageObj.type = type
            pageObj.list_id = "\(viewModel?.result.listId ?? 0)"
            pageObj.guestCount = guestCount
            pageObj.isFromVC = "DetailListViewController"
            pageObj.startDate = startDate
            pageObj.endDate = endDate
            pageObj.booking_timing = bookingTime
            pageObj.detailsModel = viewModel
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else {
            print("startDate:\(startDate) endDate:\(endDate)")
            let pageObj = ContactHostViewController()
            pageObj.type = type
            pageObj.startDate = startDate
            pageObj.endDate = endDate
            pageObj.guestCount = guestCount
            pageObj.booking_timing = bookingTime
            pageObj.detailsModel = viewModel
            self.navigationController?.pushViewController(pageObj, animated: true)
        }

    }
}
extension DetailListViewController: similarListingDelegate {
    func similarCellTapped(_ listID: String)
    {
        let pageObj = DetailListViewController()
        pageObj.listID = listID
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
}

extension DetailListViewController : likeListingDelegate {
    func likeCellTapped(_ listID: String) {
        if UserDefaultModule().getCurrentUserID() != nil {
        let pageObj = SavedDetailsViewController()
        pageObj.isEdit = false
        pageObj.listID = "\(listID)"
        self.navigationController?.pushViewController(pageObj, animated: true)
        } else {
            let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil)
            vc.viewControllerType = "push"
            navigationController?.pushViewController(vc, animated: true)
        }
    }
}
extension UILabel{
    func setImageWithLabel(_ identityVerify: String,userName: String,isDetailList: Bool = false,isListBy: Bool = false){
            /*if identityVerify == "true" {
                let imageAttachment = NSTextAttachment()
                imageAttachment.image = UIImage(named:"verification_image")
                let imageOffsetY: CGFloat = isDetailList ? -3.0 : -1.0
                imageAttachment.bounds = CGRect(x: 0, y: imageOffsetY, width: imageAttachment.image!.size.width, height: imageAttachment.image!.size.height)
                let attachmentString = NSAttributedString(attachment: imageAttachment)
                let completeText = NSMutableAttributedString(string: "")
                let myString = "\(userName) "
                let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: myString)
                completeText.append(attributedString)
                completeText.append(attachmentString)
               attributedText = completeText
            }else {
                text = "\(userName)"
            }*/
        
        
            let listbyText = isListBy ? "Listed by " : ""
//            let fullText = "\(listbyText)\(userName) "
            let fullText = listbyText + ((userName.last == " ") ? userName : "\(userName) ")
            let attributedString = NSMutableAttributedString(string: fullText)
            
            if isListBy{
                // Set "listby" text to black color
                let listbyRange = NSRange(location: 0, length: listbyText.count)
                attributedString.addAttribute(.foregroundColor, value: UIColor.black, range: listbyRange)
            }
            // Set username text to blue color
            let usernameRange = NSRange(location: listbyText.count, length: userName.count)
            let userNameColor = isListBy ? UIColor(named: "accent") ?? .white : .black
            attributedString.addAttribute(.foregroundColor, value: userNameColor, range: usernameRange)
        
            if identityVerify == "true" {
                // Create an NSTextAttachment for the verified icon
                let imageAttachment = NSTextAttachment()
                imageAttachment.image = UIImage(named: "verification_image")
                let imageOffsetY: CGFloat = isDetailList ? -2.5 : -2.0
                let extra_: CGFloat = isDetailList ? 0 : 3
                imageAttachment.bounds = CGRect(x: 0, y: imageOffsetY, width: imageAttachment.image!.size.width+extra_, height: imageAttachment.image!.size.height+extra_) // Adjust bounds as needed
                /*let attach = imageAttachment.image?.size
                print("imageAttach attach : \(attach?.width ?? CGFloat()) | \(attach?.height ?? CGFloat())")*/
                
                // Create an NSAttributedString with the image attachment and append it to the main string
                let imageString = NSAttributedString(attachment: imageAttachment)
                attributedString.append(imageString)
            }
            
            attributedText = attributedString
    }
    func setImageWithLabel11(_ identityVerify: String,userName: String,isDetailList: Bool = false,isListBy: Bool = false){
          
            let listbyText = isListBy ? "Booked by " : " "
            let fullText = listbyText + ((userName.last == " ") ? userName : "\(userName) ")
            let attributedString = NSMutableAttributedString(string: fullText)
            
            if isListBy{
                // Set "listby" text to black color
                let listbyRange = NSRange(location: 0, length: listbyText.count)
                attributedString.addAttribute(.foregroundColor, value: UIColor.black, range: listbyRange)
            }
            // Set username text to blue color
            let usernameRange = NSRange(location: listbyText.count, length: userName.count)
            let userNameColor = isListBy ? UIColor(named: "accent") ?? .white : .black
            attributedString.addAttribute(.foregroundColor, value: userNameColor, range: usernameRange)
        
            if identityVerify == "true" {
                // Create an NSTextAttachment for the verified icon
                let imageAttachment = NSTextAttachment()
                imageAttachment.image = UIImage(named: "verification_image")
                let imageOffsetY: CGFloat = isDetailList ? -2.5 : -2.0
                let extra_: CGFloat = isDetailList ? 0 : 3
                imageAttachment.bounds = CGRect(x: 0, y: imageOffsetY, width: imageAttachment.image!.size.width+extra_, height: imageAttachment.image!.size.height+extra_) // Adjust bounds as needed
                
                let imageString = NSAttributedString(attachment: imageAttachment)
                attributedString.append(imageString)
            }
            
            attributedText = attributedString
    }
}
