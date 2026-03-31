//
//  InboxViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//
//solai
import UIKit

class InboxViewController: UIViewController {
    
    @IBOutlet weak var exploreButton: UIButton!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var noStackView: UIStackView!
    @IBOutlet weak var tableView: UITableView!
    var viewModel = InboxViewModel()
    var viewType = ""
    var inboxData = [InboxResultModel]()
    var offset = 0
    var limit = 10
    var isFound = true
    var refreshControl = UIRefreshControl()

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        self.configUI()
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        
    }
    @objc func refresh(_ sender:AnyObject) {
        self.isFound = true
        self.offset = 0
        self.inboxData.removeAll()
        self.tableView.reloadData()
        self.loadData()
    }
    func configUI() {
        self.navigationController?.isNavigationBarHidden = true
        self.tableView.register(UINib(nibName: "InboxTableViewCell", bundle: nil), forCellReuseIdentifier: "InboxTableViewCell")
        self.tableView.register(UINib(nibName: "SavedHeaderTableViewCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "SavedHeaderTableViewCell")
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: UIControl.Event.valueChanged)
        tableView.addSubview(refreshControl)
        
        self.noStackView.isHidden = true
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "no_message_yet")
        self.descLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "no_message_desc")
        self.exploreButton.config(color: UIColor(named: "accent") ?? .white, font: regularFont, align: .center, title: "start_exploring")
        self.exploreButton.setBorder(color: UIColor(named: "accent") ?? .white)
        self.tableView.estimatedSectionHeaderHeight = 75
        self.tableView.sectionHeaderHeight = UITableView.automaticDimension

        self.inboxData.removeAll()
        self.offset = 0
        self.isFound = true
        self.tableView.isHidden = true
        Utility().startAnimation(viewController: self)
        self.loadData()
    }
    func loadData() {
        self.viewModel.getInboxData(user_id: "\((UserDefaultModule().getCurrentUserID() ?? ""))", offset: "\(offset)", limit: "\(limit)", type: viewType, onSuccess: { (success) in
            if !(self.viewModel.inboxModel?.status ?? false) {
                self.isFound = false
            }
            else {
                if self.viewModel.inboxModel?.result != nil {
                    self.inboxData += self.viewModel.inboxModel!.result
                }
            }
            if self.offset == 0 && self.inboxData.count == 0 && (self.view.tag == 0 || self.view.tag == 1) {
                if self.view.tag == 0 {
                    self.noStackView.isHidden = false
                    self.exploreButton.isHidden = false
                    self.descLabel.config(color: UIColor(named: "gray_color") ?? .white, font: fontRegular16, align: .left, text: "no_message_act")
                }else {
                    self.noStackView.isHidden = false
                    self.exploreButton.isHidden = true
                    self.descLabel.config(color: UIColor(named: "gray_color") ?? .white, font: fontRegular16, align: .left, text: "no_inbox_desc")
//
//                    self.headerLbl2.config(color: UIColor(named: "gray_color") ?? .white, font: fontRegular12, align: .left, text: "")
                }
                
            }
            self.refreshControl.endRefreshing()
            Utility().stopAnimation(viewController: self)
            self.tableView.isHidden = false
            self.tableView.reloadData()
        }) { (failure) in
            Utility().stopAnimation(viewController: self)
        }
    }
    
    @IBAction func exploreButtonAct(_ sender: UIButton) {
        let delegate = UIApplication.shared.delegate as! AppDelegate
        delegate.settingRootViewControllerFunction()
    }
}
extension InboxViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.inboxData.count
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if self.inboxData.count == 0 && self.view.tag == 0{
            return UITableView.automaticDimension
        }
        else if self.inboxData.count == 0 {
            return UITableView.automaticDimension
        }
        return 100
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
//        if self.inboxData.count == 0 && self.view.tag == 0{
//            return nil
//        }
        let cell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "SavedHeaderTableViewCell") as! SavedHeaderTableViewCell
        if (self.inboxData.count ) > 0 {
            cell.headerLabel.isHidden = false
            cell.descLabel.isHidden = true
            cell.exploreButton.isHidden = true
        }
        else {
            cell.headerLabel.isHidden = false
            cell.descLabel.isHidden = false
            cell.exploreButton.isHidden = true
        }
        if self.view.tag == 0 {
            cell.headerLabel.text = (Utility().language().value(forKey: "message") as? String ?? "message").capitalized
            cell.descLabel.isHidden = true
        }
        else {
            cell.headerLabel.text = (Utility().language().value(forKey: "inbox") as? String ?? "inbox").capitalized
            cell.descLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .left, text: "no_message_yet")
            cell.descLabel.isHidden = true
        }
        
        return cell
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "InboxTableViewCell") as! InboxTableViewCell
        if self.inboxData.count > indexPath.row {
            cell.loadData(self.inboxData[indexPath.row])
        }
        
        if indexPath.row == (self.inboxData.count - 1) && self.isFound == true {
            self.offset = self.inboxData.count
            self.loadData()
        }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let pageObj = ChatViewController()
        pageObj.id = self.inboxData[indexPath.row].messageId
        pageObj.userName = self.inboxData[indexPath.row].userName
        pageObj.receiverImage = self.inboxData[indexPath.row].userImage
        // for phase 2
        let inbox_result = self.inboxData[indexPath.row]
        pageObj.inbox_result = inbox_result
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
}
