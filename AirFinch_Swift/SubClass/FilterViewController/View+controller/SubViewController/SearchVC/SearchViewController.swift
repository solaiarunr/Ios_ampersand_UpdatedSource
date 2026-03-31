//
//  SearchViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 13/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import DropDown
protocol searchFilterDelegate {
    func searchFilterAct(filterStruct: FilterData, title: String)
}
class SearchViewController: UIViewController {
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var searchTextField: UITextField!
    @IBOutlet weak var closeButton: UIButton!
    @IBOutlet weak var shadowView: UIView!
    var searchArr = [listnameModel]()
    var localArr = [listnameModel]()
    var currentString = ""
    let dropDown = DropDown()
    var viewModel = ExploreViewModel()
    var locationArray = NSMutableArray()
    var delegate: searchFilterDelegate?
    var filterStruct = FilterData()

    override func viewDidLoad() {
        super.viewDidLoad()
    }
    override func viewDidDisappear(_ animated: Bool) {
        super.viewDidDisappear(animated)
        self.dropDown.hide()
    }
    override func viewWillAppear(_ animated: Bool) {
        super.viewWillAppear(animated)
        self.customUI()
    }
    func customUI() {
        tableView.tableFooterView = UIView()
        self.navigationController?.isNavigationBarHidden = true
        self.searchTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "try_toronto", Font: regular22)
        self.searchTextField.attributedPlaceholder = NSAttributedString(string: Utility().language().value(forKey: "try_toronto") as? String ?? "",attributes: [NSAttributedString.Key.foregroundColor: UIColor(named: "fifth_text") ?? .white])
        searchTextField.returnKeyType = .search
        self.shadowForView()
        self.loadData()
    }
    func shadowForView() {
        shadowView.layer.cornerRadius = 3
        shadowView.layer.shadowColor = (UIColor(named: "fifth_text") ?? .white).cgColor
        shadowView.layer.shadowOffset = CGSize(width: 0.0, height: 2)
        shadowView.layer.shadowRadius = 3
        shadowView.layer.shadowOpacity = 0.3
    }
    func loadData() {
        self.localArr = UserDefaultModule.shared.getLocationSearch()
        if self.localArr.count == 0 {
            self.tableView.isHidden = true
        }else {
            self.tableView.isHidden = false
            self.tableView.reloadData()
        }
        
    }
    @IBAction func closeButtonAct(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
    }
}
extension searchFilterDelegate {
    func searchFilterAct(filterStruct: FilterData, title: String) {
    }
}
extension SearchViewController:  UITableViewDataSource, UITableViewDelegate {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.localArr.count + 1
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 0
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        var cell = tableView.dequeueReusableCell(withIdentifier: "cell")
        if cell == nil {
            cell = UITableViewCell(style: .default, reuseIdentifier: "cell")
        }
        let imageattachment = NSTextAttachment()
        if indexPath.row < self.localArr.count {
            imageattachment.bounds = CGRect(x: 0, y: -5, width: 15, height: 15)
            imageattachment.image = UIImage(named: "searchicon")
        }else {
            imageattachment.bounds = CGRect(x: 0, y: -5, width: 15, height: 15)
            imageattachment.image = UIImage(named: "close")
        }
        let attributedString = NSMutableAttributedString(attachment: imageattachment)
        if indexPath.row < self.localArr.count {
            attributedString.append(NSMutableAttributedString(string: "   " + "\(self.localArr[indexPath.row].name ?? "")"))
        }else {
            attributedString.append(NSMutableAttributedString(string: "   clear all"))
        }
        cell?.textLabel?.config(color: UIColor(named: "primary_text") ?? .white, font: regular14, align: .left, text: "")
        cell?.textLabel?.attributedText = attributedString
        return cell!
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.row < self.localArr.count {
            filterStruct.list_name = self.localArr[indexPath.row].name
            filterStruct.list_id = self.localArr[indexPath.row].id
            self.delegate?.searchFilterAct(filterStruct: filterStruct, title: self.localArr[indexPath.row].name)
        }else {
            UserDefaultModule.shared.setLocationSearch([listnameModel]())
            self.loadData()
            self.tableView.isHidden = true
        }
        
    }
}

//MARK: Location auto complete fetcher
extension SearchViewController:  UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        self.dropDown.hide()
    }
    func textFieldDidEndEditing(_ textField: UITextField) {
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        self.viewModel.getlistData(user_id: (UserDefaultModule().getCurrentUserID() ?? "" as NSString) as String,search_key: textField.text!+string, onSuccess: { (success) in
            self.searchArr.removeAll()
            self.searchArr += (self.viewModel.listData?.result)!
            if self.searchArr.count == 0{
                self.dropDown.hide()
            }
            else
            {
                self.configLocationDropDownView()
                if self.dropDown.isHidden {
                    self.dropDown.show()
                }
            }
            Utility().stopAnimation(viewController: self)
         }) { (failure) in
             Utility().stopAnimation(viewController: self)
         }
       return true
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        let textEmpty = textField.text?.trimmingCharacters(in: .whitespaces).isEmpty ?? true
        if !textEmpty{
            filterStruct.searchVal = textField.text ?? ""
            self.dropDown.hide()
            self.delegate?.searchFilterAct(filterStruct: filterStruct, title: textField.text ?? "")
        }
        return true
    }
    func configLocationDropDownView() {
        dropDown.anchorView = self.searchTextField // UIView or UIBarButtonItem
        dropDown.bottomOffset = CGPoint(x: 0, y:(dropDown.anchorView?.plainView.bounds.height)!)
        dropDown.width = self.searchTextField.frame.width
        var countryArray = [String]()
        print("locationArray1:\(self.locationArray)")
        for i in 0...self.searchArr.count - 1 {
            countryArray.append(self.searchArr[i].name)
        }
        // The list of items to display. Can be changed dynamically
        dropDown.dataSource = countryArray
        dropDown.selectionAction = { [weak self] (index: Int, item: String) in
            guard let self = self else{return}
            self.searchTextField.resignFirstResponder()
            self.searchTextField.text = item
            self.localArr.append(self.searchArr[index])
            UserDefaultModule.shared.setLocationSearch(self.localArr)
            self.filterStruct.list_id = self.searchArr[index].id
            self.filterStruct.list_name = self.searchArr[index].name
            self.delegate?.searchFilterAct(filterStruct: self.filterStruct, title: self.searchArr[index].name)
        }
    }
}
