//
//  ProgressViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 14/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class ProgressViewController: UIViewController {
    
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    
    @IBOutlet weak var tableView: UITableView!
    var viewModel = ProgressViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.configUI()

    }

    func configUI() {
        self.navigationController?.isNavigationBarHidden = true
        self.tableView.register(UINib(nibName: "ProgressTableViewCell", bundle: nil), forCellReuseIdentifier: "ProgressTableViewCell")
        self.tableView.register(UINib(nibName: "VerifyProfileCell", bundle: nil), forCellReuseIdentifier: "VerifyProfileCell")

        self.tableView.register(UINib(nibName: "SavedHeaderTableViewCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "SavedHeaderTableViewCell")

        Utility().startAnimation(viewController: self)
        self.tableView.isHidden = true
        self.loadData()
    }
    func loadData() {
        self.viewModel.getProgressData(user_id: "\((UserDefaultModule().getCurrentUserID()!))", onSuccess: { (success) in
            Utility().stopAnimation(viewController: self)
            self.tableView.isHidden = false
            self.tableView.reloadData()
        }) { (failure) in
            Utility().stopAnimation(viewController: self)
        }
    }
}
extension ProgressViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 4
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 100
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let cell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "SavedHeaderTableViewCell") as! SavedHeaderTableViewCell
        cell.headerLabel.isHidden = false
        cell.descLabel.isHidden = true
        cell.exploreButton.isHidden = true
        cell.headerLabel.text = (Utility().language().value(forKey: "progress") as? String ?? "progress").capitalized
        //        cell.exploreButton.addTarget(self, action: #selector(startExploringButtonAct), for: .touchUpInside)
        return cell
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 3 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "VerifyProfileCell") as! VerifyProfileCell
            if self.viewModel.progressModel?.result.phoneVerified ?? false {
                cell.mobileNoVerifyImageView.image = #imageLiteral(resourceName: "active_image")
            }
            else {
                cell.mobileNoVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
            }
            if self.viewModel.progressModel?.result.emailVerified ?? false {
                cell.mailVerifyImageView.image = #imageLiteral(resourceName: "active_image")
            }
            else {
                cell.mailVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
                
            }
            if self.viewModel.progressModel?.result.profile_verified ?? false {
                cell.identityVerifyImageView.image = #imageLiteral(resourceName: "active_image")
            }
            else {
                cell.identityVerifyImageView.image = #imageLiteral(resourceName: "inactive_image")
                
            }
            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ProgressTableViewCell") as! ProgressTableViewCell
            
            if let progressData = self.viewModel.progressModel?.result {
                cell.loadData(progressData, index: indexPath.row)
            }
            return cell
        }
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.row == 0 {
            let pageObj = TransactionViewController()
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
    }
}
