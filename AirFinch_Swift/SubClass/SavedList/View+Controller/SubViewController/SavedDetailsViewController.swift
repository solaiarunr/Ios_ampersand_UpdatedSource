//
//  SavedDetailsViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 18/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class SavedDetailsViewController: UIViewController {

    @IBOutlet weak var navItem: UINavigationItem!
    @IBOutlet weak var createButton: UIButton!
    @IBOutlet weak var newWishListTextField: UITextField!
    @IBOutlet weak var newWishStackView: UIStackView!
    @IBOutlet weak var wishStackView: UIStackView!
    
    @IBOutlet weak var backItem: UIBarButtonItem!
    @IBOutlet weak var countLabel: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var stackViewBottomConst: NSLayoutConstraint!

    var viewModel = SavedListViewModel()
    var wishData: WhishedList?
    var listID = ""
    var isEdit = true
    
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
        
        self.createButton.config(color: UIColor(named: "White") ?? .white, font: regular14, align: .center, title: "create")
        
        self.createButton.backgroundColor = UIColor(named: "accent") ?? .white
        self.createButton.cornerMiniumRadius()
        self.newWishListTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "new_wish_list", Font: regularFont)
        self.textField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "", Font: semiBold22)
        self.countLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .left, text: "listings")
        
        self.textField.isUserInteractionEnabled = false
        self.tableView.register(UINib(nibName: "ProfileTabelCell", bundle: nil), forCellReuseIdentifier: "ProfileTabelCell")
        self.tableView.register(UINib(nibName: "FilterDetailsTableViewCell", bundle: nil), forCellReuseIdentifier: "FilterDetailsTableViewCell")
        self.tableView.estimatedSectionHeaderHeight = 75
        self.tableView.sectionHeaderHeight = UITableView.automaticDimension
        
        self.loadData()
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(sender:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(sender:)), name: UIResponder.keyboardWillHideNotification, object: nil)
    }
    @objc func keyboardWillShow(sender: NSNotification) {
           let info = sender.userInfo!
           let keyboardFrame: CGRect = (info[UIResponder.keyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
           self.stackViewBottomConst.constant = 20 + keyboardFrame.height
           UIView.animate(withDuration: 0.5, animations: { () -> Void in
               self.view.layoutIfNeeded()
           })
           print(self.stackViewBottomConst.constant)
           self.viewDidLayoutSubviews()
       }
       @objc func keyboardWillHide(sender: NSNotification) {
           self.stackViewBottomConst.constant = 15
           print(self.stackViewBottomConst.constant)
           UIView.animate(withDuration: 0.5, animations: { () -> Void in
               self.view.layoutIfNeeded()
           })
           //        self.bgView.frame.size.height = self.view.frame.size.height + keyboardFrame.height
       }
    func loadData() {
        Utility().startAnimation(viewController: self)

        if isEdit == true {
            backItem.image = #imageLiteral(resourceName: "left_arrow_black")
            if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
                backItem.image = #imageLiteral(resourceName: "right_arrow")
            }
            self.textField.text = wishData?.wishName ?? ""
            self.countLabel.text = "\(wishData?.listingCount ?? 0) " + (Utility().language().value(forKey: "listings") as? String ?? "")
            self.newWishStackView.isHidden = true
            self.viewModel.getWishedList(user_id: "\((UserDefaultModule().getCurrentUserID()!))", wish_id: "\(wishData?.wishId ?? 0)", onSuccess: { (success) in
                if (self.viewModel.whishedData?.result.count ?? 0) > 1{
                    self.countLabel.text = "\(self.viewModel.whishedData?.result.count ?? 0) " + (Utility().language().value(forKey: "listings") as? String ?? "")
                }else{
                    self.countLabel.text = "\(self.viewModel.whishedData?.result.count ?? 0) " + (Utility().language().value(forKey: "listing") as? String ?? "")
                }
                self.tableView.reloadData()
                Utility().stopAnimation(viewController: self)

            }) { (failure) in
                Utility().stopAnimation(viewController: self)
            }
        }
        else {
            backItem.image = #imageLiteral(resourceName: "close")
            self.navItem.rightBarButtonItem = nil
            self.wishStackView.isHidden = true
            self.viewModel.getSavedList(user_id: "\((UserDefaultModule().getCurrentUserID()!))", list_id: listID, offset: "0", limit: "0", onSuccess: { (success) in
                Utility().stopAnimation(viewController: self)

                self.tableView.reloadData()
            }) { (failure) in
                Utility().stopAnimation(viewController: self)
            }
        }
    }

    @IBAction func createButtonAct(_ sender: UIButton) {
        self.view.endEditing(true)
        if newWishListTextField.text != "" {
            self.viewModel.CreateWishList(user_id: "\((UserDefaultModule().getCurrentUserID()!))", wish_id: "\(self.wishData?.wishId ?? 0)", wish_name: self.newWishListTextField.text!, onSuccess: { (success) in
                self.newWishListTextField.text = ""
                self.view.makeToast(Utility().language().value(forKey: "create_wish") as? String ?? "create_wish")
                self.addOrRemoveList("\((self.viewModel.savedData?.result.first?.wishId ?? 0))")
            }) { (failure) in
            }
        }
        else {
            self.view.makeToast(Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields")
        }
    }
    
    @IBAction func backItem(_ sender: UIBarButtonItem) {
        self.navigationController?.popViewController(animated: true)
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
extension SavedDetailsViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if isEdit == true {
            return self.viewModel.whishedData?.result.count ?? 0
        }
        else {
            return self.viewModel.savedData?.result.count ?? 0
        }
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 0
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        if isEdit == true {
            return UITableView.automaticDimension
        }
        else {
            return 50
        }
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if isEdit == true {
            let cell = tableView.dequeueReusableCell(withIdentifier: "FilterDetailsTableViewCell") as! FilterDetailsTableViewCell
            if let res = self.viewModel.whishedData?.result {
                cell.loadRecentData(res[indexPath.row])
                cell.likeButton.tag = Int(res[indexPath.row].listId) ?? 0
            }
            cell.likeButton.addTarget(self, action: #selector(self.likeButtonAct(_:)), for: .touchUpInside)

            return cell
        }
        else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ProfileTabelCell", for: indexPath) as! ProfileTabelCell
            cell.listIcon.tintColor = UIColor(named: "accent") ?? .white
            cell.listIcon.isHidden = false
            cell.detailLabel.isHidden = true
            cell.listIcon.image = #imageLiteral(resourceName: "blank_checkbox")
            cell.listIcon.tag = 0
            if let res = self.viewModel.savedData?.result {
                if res[indexPath.row].alreadyAdded {
                    cell.listIcon.tag = 1
                    cell.listIcon.image = #imageLiteral(resourceName: "primary_checkbox")
                }
                cell.listName.text = res[indexPath.row].wishName
            }
            return cell
        }
    }
    @objc func likeButtonAct(_ sender: UIButton) {
        let pageObj = SavedDetailsViewController()
        pageObj.isEdit = false
        pageObj.listID = "\(sender.tag)"
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if isEdit == true {
            let pageObj = DetailListViewController()
            pageObj.listID = self.viewModel.whishedData?.result[indexPath.row].listId ?? ""
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else {
            let cell = tableView.cellForRow(at: indexPath) as! ProfileTabelCell
            if cell.listIcon.tag == 0 {
                cell.listIcon.image = #imageLiteral(resourceName: "accent_check_box")
                cell.listIcon.tag = 1
            }
            else {
                cell.listIcon.image = #imageLiteral(resourceName: "blank_checkbox")
                cell.listIcon.tag = 0
            }
        }
        self.addOrRemoveList("\((self.viewModel.savedData?.result[indexPath.row].wishId ?? 0))")
    }
    func addOrRemoveList(_ wishId: String) {
        self.viewModel.AddAndRemoveList(user_id: "\((UserDefaultModule().getCurrentUserID()!))", wish_id: wishId, list_id: self.listID, onSuccess: { (success) in
            self.loadData()
            //                self.view.makeToast("\(self.viewModel.resultData?.result ?? "")")
        }) { (failure) in
            
        }
    }
}
extension SavedDetailsViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.endEditing(true)
    }
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField.text != "" && isEdit == true {
            self.viewModel.CreateWishList(user_id: "\((UserDefaultModule().getCurrentUserID()!))", wish_id: "\(self.wishData?.wishId ?? 0)", wish_name: self.textField.text!, onSuccess: { (success) in
                self.wishData?.wishName = self.textField.text!
                self.loadData()
            }) { (failure) in
            }
        }
        else {
            if textField.text == "" {
                self.view.makeToast(Utility().language().value(forKey: "fill_fields") as? String ?? "fill_fields")
            }
        }
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        let currentText = textField.text ?? ""
        guard let stringRange = Range(range, in: currentText) else { return false }
        let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
        if updatedText.count > 30 {
            self.view.makeToast(Utility().language().value(forKey: "wishlist_error") as? String ?? "wishlist_error")

        }
        return updatedText.count <= 30
    }
}
