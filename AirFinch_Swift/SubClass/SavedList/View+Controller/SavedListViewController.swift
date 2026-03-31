//
//  SavedListViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 18/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class SavedListViewController: UIViewController {

    @IBOutlet weak var tableView: UITableView!
    var viewModel = SavedListViewModel()
    var offset = 0
    var limit = 10
    var isFound = true
    var whishedData = [WhishedList]()
    let delegate = UIApplication.shared.delegate as! AppDelegate

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
           self.navigationController?.isNavigationBarHidden = true
           self.configUI()
       }
       func configUI() {
           self.tableView.register(UINib(nibName: "FilterDetailsTableViewCell", bundle: nil), forCellReuseIdentifier: "FilterDetailsTableViewCell")
        self.tableView.register(UINib(nibName: "SavedHeaderTableViewCell", bundle: nil), forHeaderFooterViewReuseIdentifier: "SavedHeaderTableViewCell")
           self.tableView.estimatedSectionHeaderHeight = 75
           self.tableView.sectionHeaderHeight = UITableView.automaticDimension
           self.offset = 0
        self.whishedData.removeAll()
        Utility().startAnimation(viewController: self)
           self.loadData()
       }
       @objc func refresh(_ sender:AnyObject) {
           self.isFound = true
           self.offset = 0
           self.tableView.reloadData()
           self.loadData()
       }
    func loadData() {
        self.tableView.isHidden = true
        self.viewModel.getSavedList(user_id: "\((UserDefaultModule().getCurrentUserID()!))", list_id: "0", offset: "\(offset)", limit: "\(limit)", onSuccess: { (success) in
            if self.viewModel.savedData?.status == false {
                self.isFound = false
            }
            else {
                if self.viewModel.savedData?.result != nil {
                    let val = self.viewModel.savedData!.result.filter({$0.listingCount > 0})
                    self.whishedData += val
                }
            }
            Utility().stopAnimation(viewController: self)
            self.tableView.isHidden = false
            self.tableView.reloadData()
        }) { (failure) in
            Utility().stopAnimation(viewController: self)
        }
    }
       override func viewWillDisappear(_ animated: Bool) {
           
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
extension SavedListViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.whishedData.count
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if self.whishedData.count > 0 {
            return 100
        }
        else {
            return UITableView.automaticDimension
        }
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let cell = tableView.dequeueReusableHeaderFooterView(withIdentifier: "SavedHeaderTableViewCell") as! SavedHeaderTableViewCell
        if self.whishedData.count > 0 {
            cell.headerLabel.isHidden = false
            cell.descLabel.isHidden = true
            cell.exploreButton.isHidden = true
        }
        else {
            cell.headerLabel.isHidden = false
            cell.descLabel.isHidden = false
            cell.exploreButton.isHidden = false
        }
        cell.exploreButton.addTarget(self, action: #selector(startExploringButtonAct), for: .touchUpInside)
        return cell
    }
    @objc func startExploringButtonAct(_ sender: UIButton) {
        self.delegate.settingRootViewControllerFunction()
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "FilterDetailsTableViewCell") as! FilterDetailsTableViewCell
        if self.whishedData.count > indexPath.row {
            cell.loadWishedList(self.whishedData[indexPath.row])
        }
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let pageObj = SavedDetailsViewController()
        pageObj.isEdit = true
        pageObj.wishData = self.whishedData[indexPath.row]
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    
}
