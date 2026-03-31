

import UIKit

class ReviewPage: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    var ratingVal = Double(0)
    var reviewCount = ""
    var reviewDataArr = [ReviewStruct]()
    var viewModel = viewDetailsViewModel()
    var offset = 0
    var listId = 0
    var userID = "0"
    var posted_user_name = ""
var reviewerid = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        self.configCell()
        self.view.addSubview(indicatorView)
        Utility().startAnimation(viewController: self)
   
        if listId != 0 {
            self.loadListReview()
        }
        else {
            self.loadHostReview()
        }
        
        // Do any additional setup after loading the view.
    }
    func loadListReview() {
        let callParsObj = CallParsingFunction()
        Utility().startAnimation(viewController: self)

        callParsObj.readReview(user_id: userID, list_id: "\(self.listId)", offset: "\(offset)", limit: "20", onSuccess: {response in
            print("readReview:\(response)")
            if response.count > 0 {
                if self.offset == 0 {
                    self.reviewDataArr = response
                }
                else {
                    self.reviewDataArr = response
                }
            }
            Utility().stopAnimation(viewController: self)
            self.tableView.reloadData()
        }) { (error) in
            print(error)
            Utility().stopAnimation(viewController: self)
        }
    }
    func loadHostReview() {
        let callParsObj = CallParsingFunction()
        Utility().startAnimation(viewController: self)

        callParsObj.readHostReview(user_id: userID,  offset: "\(offset)", limit: "20", onSuccess: { (response) in
            print("loadHostReview:\(response)")
            if response.count > 0 {
                if self.offset == 0 {
                    self.reviewDataArr = response
                }
                else {
                    self.reviewDataArr = response
                }
            }
            Utility().stopAnimation(viewController: self)
            self.tableView.reloadData()
        }) { (error) in
            print(error)
            Utility().stopAnimation(viewController: self)
        }
    }
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)

        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)

    }
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 0 {
                self.navigationController?.popViewController(animated: true)
            }
        }
    }
    func configCell() {
        self.tableView.register(UINib(nibName: "ReviewCell", bundle: nil), forCellReuseIdentifier: "ReviewCell")
        self.tableView.register(UINib(nibName: "ReviewHeaderCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "ReviewHeaderCell")
        self.tableView.estimatedSectionHeaderHeight = 50
        self.tableView.sectionHeaderHeight = UITableView.automaticDimension
    }

    /*
    // MARK: - Navigation
    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    
    @objc func userDataStackTapped(_ sender: UITapGestureRecognizer) {
        if let tappedView = sender.view {
            let row = tappedView.tag   // ✅ this is your indexPath.row
            let reviewerId = "\(self.reviewDataArr[row].reviewer_id)"
            
            DispatchQueue.main.async {
               
                if "\(self.viewModel.detailsModel?.result.hostId ?? 0)" != "\(UserDefaultModule().getCurrentUserID() ?? "")" {
                    let pageObj = ProfilePage()
                    pageObj.isUser = false
                    pageObj.listUser = reviewerId
                    pageObj.listID = String(self.listId)
                    self.navigationController?.pushViewController(pageObj, animated: true)
                }
               
            }
        }
    }
    
    @objc func reviewTitleLabelTapped(_ sender: UITapGestureRecognizer) {
        if let tappedView = sender.view {
            let row = tappedView.tag   // ✅ this is your indexPath.row
            let listId = "\(self.reviewDataArr[row].list_id)"
            DispatchQueue.main.async {
                if "\(self.viewModel.detailsModel?.result.hostId ?? 0)" != "\(UserDefaultModule().getCurrentUserID() ?? "")" {
                    let pageObj = DetailListViewController()
                    pageObj.listID = listId
                    self.navigationController?.pushViewController(pageObj, animated: true)
                }
               
            }
        }
    }




}
extension ReviewPage: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.reviewDataArr.count
    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ReviewCell") as! ReviewCell
        // Enable user interaction
        cell.userDataStackView.tag = indexPath.item
        cell.userDataStackView.isUserInteractionEnabled = true
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(userDataStackTapped(_:)))
        cell.userDataStackView.addGestureRecognizer(tapGesture)
        
        
        cell.reviewTitleLabel.tag = indexPath.item
        cell.reviewTitleLabel.isUserInteractionEnabled = true
           let tapGestureone = UITapGestureRecognizer(target: self, action: #selector(reviewTitleLabelTapped))
        // Add tap gesture
        cell.reviewTitleLabel.addGestureRecognizer(tapGestureone)
        
        cell.loadHostReviewData(self.reviewDataArr[indexPath.row])
        return cell
    }
    
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
       // return 130
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let cell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "ReviewHeaderCell") as! ReviewHeaderCell
        cell.configData(reviewCount: reviewCount, RatingValue: ratingVal,postedName: self.posted_user_name)
        /*
        if self.listId != 0 {
            let reviewFor = (Utility().language().value(forKey: "reviews") as? String ?? "")
            let userDetails = UserDefaultModule.shared.getLoginData()
            cell.titleLabel.text = "\(reviewCount) \(reviewFor) "
        }
        */
        return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {


    }
}
