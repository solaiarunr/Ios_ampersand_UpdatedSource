//
//  SettingTableViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 25/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import MessageUI

class SettingTableViewController: UITableViewController {
        
    var titleString = ""
    var languageArray = ["english", "french"]
    var viewModel = SettingViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        tableView.rowHeight = UITableView.automaticDimension
        tableView.estimatedRowHeight = 70

    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.configUI()
       
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    func loadData() {
        if titleString == "currency" {
            self.viewModel.getCurrencyList(user_id: UserDefaultModule.shared.getCurrentUserID()! as String, onSuccess: { (success) in
                print(success)
                
                if (self.viewModel.currencyData?.currencylist.count ?? 0) > Int(self.viewModel.currencyData?.defaultCurrency ?? "0") ?? 0 {
                    DEFAULT_CURRENCY = self.viewModel.currencyData?.currencylist[Int(self.viewModel.currencyData?.defaultCurrency ?? "0") ?? 0].currencySymbol ?? "$"
                }
                self.tableView.reloadData()
            }) { (error) in
                print(error)
            }
        }
        else if titleString == "contactUs" {
            self.viewModel.getAdminData(onSuccess: { (success) in
                self.tableView.reloadData()
            }) { (fail) in
                print(fail)
            }
        }
        else if titleString == "help" {
            
        }
        
    }
    func configUI() {
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: Utility().language().value(forKey: titleString) as? String ?? "", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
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
    // MARK: - Table view data source

    override func numberOfSections(in tableView: UITableView) -> Int {
        // #warning Incomplete implementation, return the number of sections
        return 1
    }
    override func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    override func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if self.titleString == "currency" {
            return (self.viewModel.currencyData?.currencylist.count ?? 0)
        }
        else if titleString == "contactUs" {
            return 4
        }
        else if titleString == "changeLanguage"{
            return languageArray.count
        }
        return 0
    }

    override func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "ProfileTabelCell", for: indexPath) as! ProfileTabelCell
        cell.listName.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "")

        cell.listIcon.tintColor = UIColor(named: "accent") ?? .white
        cell.listIcon.isHidden = false
        cell.detailLabel.isHidden = true
        cell.listIcon.image = #imageLiteral(resourceName: "blank_checkbox")
        cell.listIcon.tag = 0
        if self.titleString == "currency" {
            let tag = Int(self.viewModel.currencyData?.defaultCurrency ?? "0")
            cell.listName.text = (self.viewModel.currencyData?.currencylist[indexPath.row].currencyName ?? "") + " (\(self.viewModel.currencyData?.currencylist[indexPath.row].currencyCode ?? ""))"
            if tag == (Int(self.viewModel.currencyData?.defaultCurrency ?? "0") ?? 0) {
                if self.viewModel.currencyData?.currencylist[indexPath.row].currencyId == "\(tag ?? 0)"{
                    cell.listIcon.image = #imageLiteral(resourceName: "primary_checkbox")
                }
            }
        }
        else if self.titleString == "changeLanguage" {
            cell.listName.text = Utility().language().value(forKey: self.languageArray[indexPath.row]) as? String
            if UserDefaultModule.shared.getAppLanguage().lowercased() == self.languageArray[indexPath.row] {
                cell.listIcon.image = #imageLiteral(resourceName: "primary_checkbox")
            }
        }
        else if self.titleString == "contactUs" {
            cell.listIcon.tintColor = UIColor(named: "primary_text") ?? .white
            if indexPath.row == 0 {
             //   cell.listName.text = self.viewModel.adminData?.result.contactDetails.address
                cell.listName.text = "Unit 1001 One Global Place, 5th Ave. cor. 25th St., Bonifacio Global City, Taguig City, 1634."//self.viewModel.adminData?.result.contactDetails.address
                cell.listIcon.image = #imageLiteral(resourceName: "contact_address")
                
            }
            if indexPath.row == 1 {
             //   cell.listName.text = self.viewModel.adminData?.result.contactDetails.address
                cell.listName.text = Utility.shared.language().value(forKey: "App_Name_Desc") as? String ?? "Ampersand: Rent & Share"
                cell.listIcon.image = #imageLiteral(resourceName: "FaceBook_Icon")
                
            }
            else if indexPath.row == 2 {
                cell.listIcon.image = #imageLiteral(resourceName: "message_icon")
//                cell.listName.text = self.viewModel.adminData?.result.contactDetails.email
                cell.listName.attributedText = NSAttributedString(string: (self.viewModel.adminData?.result.contactDetails.email ?? ""), attributes:
                    [.underlineStyle: NSUnderlineStyle.single.rawValue])
                cell.listName.textColor = UIColor(named: "primary") ?? .white
            }
            else if indexPath.row == 3{
                cell.listIcon.image = #imageLiteral(resourceName: "contact_phone")
                cell.listName.text = self.viewModel.adminData?.result.contactDetails.phone
            }
        }
        return cell
    }
    
    override func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if self.titleString == "currency" {
            let currencyID = (self.viewModel.currencyData?.currencylist[indexPath.row].currencyId ?? "1")
            self.viewModel.currencyData?.defaultCurrency = currencyID
            self.tableView.reloadData()
            
            self.viewModel.changeCurrency(user_id: UserDefaultModule.shared.getCurrentUserID()! as String, currency_id: currencyID, onSuccess: { (success) in
                                   
                DEFAULT_CURRENCY = self.viewModel.currencyData?.currencylist[indexPath.row].currencySymbol ?? "$"
                
                DispatchQueue.main.asyncAfter(deadline: .now()+0.2) {
                                       self.navigationController?.popViewController(animated: true)
                                   }

            }) { (failure) in
                self.view.makeToast(Utility().language().value(forKey: "failed") as? String)

            }
            
        }
        else if self.titleString == "changeLanguage" {
            UserDefaultModule.shared.setAppLanguage(language: self.languageArray[indexPath.row].capitalized)
            let appDelegate = UIApplication.shared.delegate as! AppDelegate
            appDelegate.setLanguage(languageName: self.languageArray[indexPath.row].capitalized)

        }
        else if self.titleString == "contactUs" {
            switch indexPath.row {
            case 0,1: break
            case 3:
                let urlString = "tel://\(self.viewModel.adminData?.result.contactDetails.phone ?? "")"
                if let url = URL(string: urlString) {
                    if UIApplication.shared.canOpenURL(url) {
                        UIApplication.shared.open(url, options: [:], completionHandler: nil)
                    }
                }
                break
            case 2:
                sendEmail()
                break
            default: break
            }
            /*if indexPath.row != 0 {
                var urlString = ""
                if indexPath.row == 2 {
                    urlString = "tel://\(self.viewModel.adminData?.result.contactDetails.phone ?? "")"
                    if let url = URL(string: urlString) {
                        if UIApplication.shared.canOpenURL(url) {
                            UIApplication.shared.open(url, options: [:], completionHandler: nil)
                        }
                    }
                }
                else if indexPath.row == 1{
                    sendEmail()
//                    urlString = "message://\(self.viewModel.adminData?.result.contactDetails.email ?? "")"
                }
                
            }*/
            
        }
    }
    func sendEmail() {
        if MFMailComposeViewController.canSendMail() {
            let mail = MFMailComposeViewController()
            mail.mailComposeDelegate = self
            mail.setToRecipients([(self.viewModel.adminData?.result.contactDetails.email ?? "")])
            mail.setMessageBody("", isHTML: true)

            present(mail, animated: true)
        } else {
            // show failure alert
        }
    }
}
extension SettingTableViewController: MFMailComposeViewControllerDelegate {
    func mailComposeController(_ controller: MFMailComposeViewController, didFinishWith result: MFMailComposeResult, error: Error?) {
        controller.dismiss(animated: true)
    }
}
