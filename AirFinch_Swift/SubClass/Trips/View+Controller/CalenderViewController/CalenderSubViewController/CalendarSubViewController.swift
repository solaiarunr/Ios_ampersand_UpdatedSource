//
//  CalendarSubViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 16/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class CalendarSubViewController: UIViewController {

    //MARK:-Outlets
    @IBOutlet weak var scrollView: UIScrollView!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var availabilityTitleLabel: UILabel!
    @IBOutlet weak var availabilityLabel: UILabel!
    @IBOutlet weak var availabilityCheckBoxButton: UIButton!
    @IBOutlet weak var blockedLabel: UILabel!
    @IBOutlet weak var blockedCheckBoxButton: UIButton!
    @IBOutlet weak var priceStackView: UIStackView!
    @IBOutlet weak var pricingLabel: UILabel!
    @IBOutlet weak var pricingTextField: UITextField!
    @IBOutlet weak var pricedurationLabel: UILabel!
    @IBOutlet weak var currencyLabel: UILabel!
    @IBOutlet weak var basePriceLabel: UILabel!
    @IBOutlet weak var addNotesLabel: UILabel!
    @IBOutlet weak var optionalLabel: UILabel!
    @IBOutlet weak var notesTextField: UITextField!
    @IBOutlet weak var saveButton: UIButton!
    
    //MARK:-Variables
    var calenderArr = [CalendarBlockModel]()
    var calenderModel: CalendarResultModel!
    var currency_code = ""
    var currency_symbol = ""
    var priceText = ""
    var viewModel = TripsViewModel()
    var status = ""
    var basePrice = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.configUI()
    }
    
    func configUI() {
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: "", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.navigationController?.isNavigationBarHidden = false
        self.dateLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontsemi25, align: .left, text: "")
        self.availabilityTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: tableHeaderFont, align: .left, text: "availability")
        self.availabilityLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .left, text: "available")
        self.blockedLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .left, text: "blocked")
        self.pricingLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: tableHeaderFont, align: .left, text: "pricing")
        self.pricedurationLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "price_text")
        self.currencyLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .left, text: "")
        self.basePriceLabel.config(color: UIColor(named: "accent") ?? .white, font: regular14, align: .left, text: "base_price")
        self.addNotesLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: tableHeaderFont, align: .left, text: "add_note")
        self.optionalLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "optional")
        self.pricingTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "", Font: regularFont)
        self.notesTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "", Font: regularFont)
        self.saveButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "save")
        self.saveButton.cornerMiniumRadius()
        self.saveButton.backgroundColor = UIColor(named: "accent") ?? .white
        let toolBar = UIToolbar().ToolbarPiker(mySelect: #selector(self.dismissPicker))
        self.pricingTextField.inputAccessoryView = toolBar
        self.notesTextField.inputAccessoryView = toolBar

        //self.loadData()
        
        // updateValue
       // self.currencyLabel.text = "(\(currency_code) \(currency_symbol))"
        self.currencyLabel.text = "\(currency_symbol) "

        if self.calenderArr.contains(where: {$0.listStatus == "blocked"}) {
            self.checkBoxButtonAct(self.blockedCheckBoxButton)
            blockedCheckBoxButton.tintColor = UIColor(named: "accent") ?? .white
            self.priceStackView.isHidden = true
        }
        else {
            self.checkBoxButtonAct(self.availabilityCheckBoxButton)
            availabilityCheckBoxButton.tintColor = UIColor(named: "accent") ?? .white
            self.priceStackView.isHidden = false
        }
        var lowVal = [Int]()
        var highVal = [Int]()
        for date in calenderArr {
            if date.price != self.calenderModel.price {
                if (Int(self.calenderModel.price) ?? 0) > (Int(date.price) ?? 0) {
                    lowVal.append((Int(date.price) ?? 0))
                }
                else {
                    highVal.append((Int(date.price) ?? 0))
                }
            }
        }
        lowVal.sort()
        highVal.sort()
        if calenderArr.count > 1 {
            if lowVal.count != 0 && highVal.count != 0 {
                priceText = "\(lowVal.first ?? 0) - \((highVal.last ?? 0))"
            }
            else if lowVal.count != 0 && highVal.count == 0 {
                priceText = "\(lowVal.first ?? 0) - \((self.calenderModel.price ?? "0"))"
            }
            else if lowVal.count == 0 && highVal.count != 0 {
                priceText = "\((self.calenderModel.price ?? "0")) - \((highVal.first ?? 0))"
            }
            else {
                priceText = "\((self.calenderModel.price ?? "0"))"
            }
        }
        else {
            
            if calenderArr.count > 0 {
                priceText = "\(Int(calenderArr.first?.price ?? "0") ?? 0)"
            }
            else {
                priceText = "\((self.calenderModel.price ?? "0"))"
            }
           
        }
        self.pricingTextField.text = priceText
        
        if self.calenderArr.count == 1 {
            self.dateLabel.text = "\(Utility().timeStampWithDateFormat(timeStamp: "\(self.calenderArr.first?.startDate ?? 0)", dateFormat: "dd MMM"))"
        }
        else {
            self.dateLabel.text = "\(self.calenderArr.count) \(Utility().language().value(forKey: "dates_selected") as? String ?? "")"
        }
        let notificationCenter = NotificationCenter.default
        notificationCenter.addObserver(self, selector: #selector(adjustForKeyboard), name: UIResponder.keyboardWillHideNotification, object: nil)
        notificationCenter.addObserver(self, selector: #selector(adjustForKeyboard), name: UIResponder.keyboardWillChangeFrameNotification, object: nil)
    }
    @objc func adjustForKeyboard(notification: Notification) {
        guard let keyboardValue = notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue else { return }

        let keyboardScreenEndFrame = keyboardValue.cgRectValue
        let keyboardViewEndFrame = view.convert(keyboardScreenEndFrame, from: view.window)

        if notification.name == UIResponder.keyboardWillHideNotification {
            scrollView.contentInset = .zero
        } else {
            scrollView.contentInset = UIEdgeInsets(top: 0, left: 0, bottom: keyboardViewEndFrame.height - view.safeAreaInsets.bottom, right: 0)
        }

        scrollView.scrollIndicatorInsets = scrollView.contentInset
    }
    @objc func dismissPicker()
    {
        self.view.endEditing(true)
    }
    func loadData() {
        Utility().startAnimation(viewController: self)

        ListViewModel().basePriceData(currency_code: self.currency_code, onSuccess: { (success) in
            self.basePriceLabel.text = (Utility().language().value(forKey: "base_price") as? String ?? "base_price") + (" \(self.currency_symbol) \(success)")
            self.basePrice = success
            Utility().stopAnimation(viewController: self)

        }) { (failure) in
            
        }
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
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    @IBAction func checkBoxButtonAct(_ sender: UIButton) {
        sender.setImage(#imageLiteral(resourceName: "primary_checkbox"), for: .normal)
        sender.tintColor = UIColor(named: "accent") ?? .white

        if sender == availabilityCheckBoxButton {
            self.blockedCheckBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
            self.blockedCheckBoxButton.tintColor = UIColor(named: "TitleColor") ?? .white
            self.priceStackView.isHidden = false
            self.status = "available"
        }
        else {
            self.availabilityCheckBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
            self.availabilityCheckBoxButton.tintColor = UIColor(named: "TitleColor") ?? .white
            self.priceStackView.isHidden = true
            self.status = "blocked"
        }
    }
    
    @IBAction func saveButtonAct(_ sender: UIButton) {
        var price = ""
        var isValid = true
                
        
        
        if self.pricingTextField.text != "" {
            if self.pricingTextField.text == self.calenderModel.price && self.status != "blocked" {
                self.status = "default"
            }
            else if Double(self.pricingTextField.text!) ?? Double(0) < Double(self.basePrice) ?? Double(0) {
                isValid = false
            }
            else {
                price = self.pricingTextField.text!
            }
            
        }
        else {
            if self.status == "available" {
                price = self.calenderModel.price
            }
            else {
                price = "0"
            }
        }
        
        if isValid {
            Utility().startAnimation(viewController: self)
            var dict = [[String: String]]()
            for val in self.calenderArr {
                let cal: [String: String] = ["date":"\(val.startDate ?? 0)", "date_status": "\(val.listStatus ?? "")"]
                dict.append(cal)
            }
            let data = try! JSONSerialization.data(withJSONObject: dict, options:.prettyPrinted)
            let jsonStr  = String(data: data, encoding: String.Encoding(rawValue: String.Encoding.utf8.rawValue))
            print(jsonStr ?? "")
            
            self.viewModel.chageCalenderStatus(user_id: "\((UserDefaultModule().getCurrentUserID()!))", list_id: "\(self.calenderModel.listId ?? 0)", calendar: jsonStr ?? "", status: self.status, price: price, notes: self.notesTextField.text!, onSuccess: { (success) in
                Utility().stopAnimation(viewController: self)
                self.navigationController?.popViewController(animated: true)
            }) { (failure) in
                Utility().stopAnimation(viewController: self)
            }
        }
        else {
            self.view.makeToast(Utility().language().value(forKey: "price_base_price") as? String ?? "price_base_price")
        }
    }
}
