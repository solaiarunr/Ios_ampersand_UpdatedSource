//
//  NotificationPage.swift
//  AirFinch_Swift
//
//  Created by BTMani on 29/05/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import NVActivityIndicatorView

class NotificationPage: UIViewController,UITableViewDelegate,UITableViewDataSource {

    @IBOutlet weak var loaderView: NVActivityIndicatorView!
    @IBOutlet weak var notificationErrorLabel: UILabel!
    @IBOutlet weak var notificationTableView: UITableView!
    var notificationMainArray = NSMutableArray()
    var viewModel = NotificationViewModel()
    var limit = 10
    var offset = 0
    var isFound = true
    var refreshControl = UIRefreshControl()
    var notificationList = [NotificationResultModel]()
    var isFromPushNotification = false
    let appDelegate = UIApplication.shared.delegate as! AppDelegate

    override func viewDidLoad()
    {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
//        performSelector(inBackground: #selector(self.getDataFromService), with: nil)
        notificationTableView.register(UINib(nibName: "NotificationCell", bundle: nil), forCellReuseIdentifier: "NotificationCell")
        notificationTableView.estimatedRowHeight = 70.0  //Give an approximation here
        notificationTableView.rowHeight = UITableView.automaticDimension
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.configUI()
    }
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)

    }
    func configUI() {
        self.offset = 0
        self.notificationList.removeAll()

        self.navigationController?.isNavigationBarHidden = false
       
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: Utility().language().value(forKey: "notifications") as? String ?? "", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)

        self.notificationErrorLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .center, text: "empty_notification")
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: UIControl.Event.valueChanged)
        notificationTableView.addSubview(refreshControl)
        Utility().startAnimation(viewController: self)
        self.loadData()
    }
    @objc func refresh(_ sender:AnyObject) {
        self.isFound = true
        self.notificationList.removeAll()
        self.offset = 0
        self.notificationTableView.reloadData()
        self.loadData()
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            
            if isFromPushNotification{
                self.appDelegate.addingElementsToObjects()
                self.appDelegate.settingRootViewControllerFunction(0)
            }else{
                if isLeft == 0 {
                    self.navigationController?.popViewController(animated: true)
                }
            }
        }
    }
    func loadData() {
        notificationErrorLabel.isHidden = true
        self.viewModel.getAllNotification(user_id: UserDefaultModule.shared.getCurrentUserID()! as String, offset: "\(offset)",limit: "10", onSuccess: { (success) in
            if self.viewModel.getAllNotification?.status == false {
                if self.notificationList.count == 0 {
                    self.notificationErrorLabel.isHidden = false
                }
                self.isFound = false
            }
            else {
                if self.viewModel.getAllNotification?.result != nil {
                    self.notificationList += self.viewModel.getAllNotification!.result
                }
                self.notificationTableView.reloadData()
            }
            self.refreshControl.endRefreshing()
            self.loaderView.isHidden = true
            self.loaderView.stopAnimating()
            Utility().stopAnimation(viewController: self)
        }) { (failure) in
            self.refreshControl.endRefreshing()
            if self.notificationList.count == 0 {
                self.notificationErrorLabel.isHidden = false
            }
            self.loaderView.isHidden = true
            self.loaderView.stopAnimating()
            Utility().stopAnimation(viewController: self)
        }
    }
    
    // MARK: - UITableViewDataSource
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.notificationList.count
    }
    
    func tableView(_ tableView: UITableView,
                   heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        return UITableView.automaticDimension
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "NotificationCell") as! NotificationCell
        cell.loadData(notificationModel: self.notificationList[indexPath.row])
        if indexPath.row == (self.notificationList.count - 1) && self.isFound == true {
            self.offset = self.notificationList.count
            self.loaderView.isHidden = false
            self.loaderView.startAnimating()
            self.loadData()
        }
        cell.notificationLabel.tag = (indexPath.section * 1000) + indexPath.row
        cell.notificationLabel.isUserInteractionEnabled = true
        cell.notificationLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapLabel(gesture:))))
        return cell
    }
    @objc func tapLabel(gesture: UITapGestureRecognizer) {
        var sec = 0
        var row = 0
        if let labelView = gesture.view as? UILabel {
            sec = labelView.tag / 1000
            row = labelView.tag % 1000
        }
        if let cell = notificationTableView.cellForRow(at: IndexPath(row: row, section: sec)) as? NotificationCell {
            let text = (cell.notificationLabel.text)!
            let notify = self.notificationList[row]
            let nameRange = (text as NSString).range(of: notify.userName)
            let listNameRange = (text as NSString).range(of: notify.listName)
            let reserveRange = (text as NSString).range(of: "reservation")

            if gesture.didTapAttributedTextInLabel(label: cell.notificationLabel, inRange: nameRange) {
                let pageObj = ProfilePage()
                pageObj.isUser = false
                pageObj.listUser = "\(notify.userId ?? 0)"
                self.navigationController?.pushViewController(pageObj, animated: true)
            }

                else if gesture.didTapAttributedTextInLabel(label: cell.notificationLabel, inRange: reserveRange){
                let pageObj = ReviewAndPayViewController()
                pageObj.list_id = "\(notify.listId ?? 0)"
                pageObj.type = "inquiry"
                pageObj.id = notify.id ?? ""
                pageObj.order_id =  notify.order_id ?? ""
                self.navigationController?.pushViewController(pageObj, animated: true)
            } else {
                print("Tapped none")
            }
        }
    }
    
    // MARK: - UITableViewDelegate
    
    func tableView(_ tableView: UITableView,
                   didSelectRowAt indexPath: IndexPath){
    }
    
    
    @IBAction func backBtnTapped(_ sender: Any) {
        self.navigationController?.popViewController(animated: true)
    }
}
