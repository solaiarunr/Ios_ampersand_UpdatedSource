//
//  HelpTableViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 27/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class HelpTableViewController: UITableViewController {
        
    
    var viewModel = HelpViewModel()

    override func viewDidLoad() {
        super.viewDidLoad()

    }
    override func viewWillAppear(_ animated: Bool) {
        self.configUI()
    }
    func loadData() {
        self.viewModel.getHelpList(onSuccess: { (success) in
            self.tableView.reloadData()
        }) { (failure) in
            
        }
        
    }
    func configUI() {
        self.navigationController?.isNavigationBarHidden = false
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: Utility().language().value(forKey: "help") as? String ?? "", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)

        self.tableView.register(UINib(nibName: "ProfileTabelCell", bundle: nil), forCellReuseIdentifier: "ProfileTabelCell")
        self.loadData()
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
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)

    }
    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }

    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.viewModel.helpData?.result.count ?? 0
    }
    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ProfileTabelCell", for: indexPath) as! ProfileTabelCell
        cell.listIcon.isHidden = true
        cell.detailLabel.isHidden = true
        cell.listName.text = self.viewModel.helpData?.result[indexPath.row].title ?? ""
        // Configure the cell...

        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
         let pageObj = TermsAndCoditionPage()
        pageObj.termsString = (self.viewModel.helpData?.result[indexPath.row].mainContent ?? "") + (self.viewModel.helpData?.result[indexPath.row].subContent ?? "")
        pageObj.titleString = (self.viewModel.helpData?.result[indexPath.row].title ?? "").lowercased()
               self.navigationController?.pushViewController(pageObj, animated: true)
    }
  
    
}
