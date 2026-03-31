//
//  BirthdaySignUp.swift
//  AirFinch_Swift
//
//  Created by HTS-SERVICETEAM on 18/01/19.
//  Copyright © 2019 BTMani. All rights reserved.
//

import UIKit

class BirthdaySignUp: UIViewController, UITextFieldDelegate{

    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var titleDescLbl: UILabel!
    @IBOutlet weak var birthdayLbl: UILabel!
    @IBOutlet weak var birthdayDateTF: UITextField!
    @IBOutlet weak var nextBtnTapped: UIButton!
    @IBOutlet weak var lineView: UIView!
    @IBOutlet weak var backBtn: UIButton!
    let child = SpinnerViewController()
    
    var datePicker = UIDatePicker()
    var delegate = UIApplication.shared.delegate as! AppDelegate
    var date = String()
    let language : NSDictionary = Utility().language()
    
    var viewModel = NotificationViewModel()
    override func viewDidLoad() {
        super.viewDidLoad()
        
        self.titleLbl.config(color: UIColor(named: "White") ?? .white, font: boldLargeFont, align: .left, text: "BirthdayPageTitle")
        self.titleDescLbl.config(color: UIColor(named: "White") ?? .white, font: fontRegular18, align: .left, text: "birthdayPageDesc")
        self.birthdayLbl.config(color: UIColor(named: "White") ?? .white, font: fontRegular16, align: .left, text: "birthday")

        
        self.birthdayDateTF.text = ""
        self.birthdayDateTF.textColor = UIColor(named: "White") ?? .white
        self.birthdayDateTF.delegate = self

//        let navigateBtn = UIButton()
//        navigateBtn.frame = CGRect(x: self.backBtn.frame.origin.x+self.backBtn.frame.width+30, y: 40, width: 25, height: 25)
//        navigateBtn.setTitle("cal", for: .normal)
//        navigateBtn.setTitleColor(UIColor.red, for: .normal)
//        navigateBtn.layer.backgroundColor = lineColor.cgColor
//        navigateBtn.addTarget(self, action: #selector(calendarFunc(_:)), for: .touchUpInside)
//        self.view.addSubview(navigateBtn)
        
//        if (self.delegate.tempDetailsDict.value(forKey: "birthday") != nil){
//            self.birthdayDateTF.text = "\(self.delegate.tempDetailsDict.value(forKey: "birthday")!)"
//        }
        
        self.datePicker.datePickerMode = .date
        if #available(iOS 13.4, *) {
            self.datePicker.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        self.birthdayDateTF.inputView = self.datePicker
       // self.datePicker.date = Calendar.current.date(byAdding: .year, value: -18, to: Date())!
        self.datePicker.date = Utility.calendar.date(byAdding: .year, value: -18, to: Date())!
        self.datePicker.addTarget(self, action: #selector(datepickerChanged(datePicker:)), for: .valueChanged)
        self.view.backgroundColor = AppGreen
        let gregorian: NSCalendar = NSCalendar(calendarIdentifier: NSCalendar.Identifier.gregorian)!
        let currentDate: NSDate = NSDate()
        let components: NSDateComponents = NSDateComponents()
        
        components.year = -18
        let minDate: NSDate = gregorian.date(byAdding: components as DateComponents, to: currentDate as Date, options: NSCalendar.Options(rawValue: 0))! as NSDate
        
        components.year = -150
        let maxDate: NSDate = gregorian.date(byAdding: components as DateComponents, to: currentDate as Date, options: NSCalendar.Options(rawValue: 0))! as NSDate
        
        self.datePicker.minimumDate = minDate as Date
        self.datePicker.maximumDate = maxDate as Date
        
        
        let nextBtnImg = UIImageView()
        nextBtnImg.frame = CGRect(x: (self.nextBtnTapped.frame.width/2)-10, y: (self.nextBtnTapped.frame.height/2)-10, width: 20, height: 20)
        nextBtnImg.image = #imageLiteral(resourceName: "right_next")
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            nextBtnImg.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
            
        }
        nextBtnImg.tintColor = UIColor(named: "accent") ?? .white
        nextBtnImg.backgroundColor = UIColor(named: "White") ?? .white
        self.nextBtnTapped.addSubview(nextBtnImg)
        self.nextBtnTapped.layer.cornerRadius = self.nextBtnTapped.frame.width/2
        self.nextBtnTapped.layer.masksToBounds = true
        self.nextBtnTapped.clipsToBounds = true
        self.nextBtnTapped.isHidden = true
        self.nextBtnTapped.backgroundColor = UIColor(named: "White") ?? .white
        
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(viewTapped(GestureRecogonizer:)))
        tapGesture.numberOfTapsRequired = 1
        view.addGestureRecognizer(tapGesture)
        
        let toolBar = UIToolbar().ToolbarPiker(mySelect: #selector(self.dismissPicker))
        self.birthdayDateTF.inputAccessoryView = toolBar
        
        self.lineView.backgroundColor = UIColor(named: "White") ?? .white
        
        // Do any additional setup after loading the view.
        
        print(self.delegate.tempDetailsDict)
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return UIStatusBarStyle.lightContent
    }
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.customRightBarButtonView(title: "", fColor: "White", fontName: fontRegular16, imageName: "back", isLeft: true, vc: self, transparantView: true)

        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
    }
    override func viewDidDisappear(_ animated: Bool) {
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

    override func viewWillAppear(_ animated: Bool) {
        print(self.delegate.tempDetailsDict)
    }
//    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
//        let pageObj = CalendarPickerPage()
//        self.present(pageObj, animated: true, completion: nil)
//        return true
//    }
    
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
    }
    
    @objc func dismissPicker()
    {
        if (self.birthdayDateTF.text!.count > 0){
            self.nextBtnTapped.isHidden = false
            self.view.endEditing(true)
        }else{
            self.birthdayDateTF.resignFirstResponder()
        }
        
    }

//    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
//        self.view.endEditing(true)
//        self.birthdayDateTF.resignFirstResponder()
//        return true
//    }
    
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    
    @objc func viewTapped(GestureRecogonizer: UIGestureRecognizer){
//        self.view.endEditing(true)
    }
    
    @objc func datepickerChanged(datePicker: UIDatePicker){
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd/MM/yyyy"
        
        print(self.datePicker.date)
        self.birthdayDateTF.text = dateFormatter.string(from: self.datePicker.date)
        print(birthdayDateTF.text!)
//        let showDate = dateFormatter.date(from: "\(self.birthdayDateTF.text!)")
        let inputFormatter = DateFormatter()
        inputFormatter.dateFormat = "MM-dd-yyyy"
        self.date = "\(inputFormatter.string(from: self.datePicker.date))"
        print(self.date)
//        self.view.endEditing(true)
        
    }
    @objc func calendarFunc(_ sender: UIButton){
        let pageObj = CalendarPickerPage()
        pageObj.modalPresentationStyle = .fullScreen
        self.navigationController?.present(pageObj, animated: true, completion: nil)
    }
    @IBAction func backBtnTapped(_ sender: Any) {
        self.dismiss(animated: true, completion: nil)
    }
    @IBAction func nextBtnTapped(_ sender: Any) {
        self.delegate.tempDetailsDict.setValue("\(self.date)", forKey: "date_of_birth")
        print("signupData:\(self.delegate.tempDetailsDict)")
        self.createSpinnerView(child)
        let callParsObj = CallParsingFunction()
        callParsObj.signUp(params: self.delegate.tempDetailsDict, onSuccess: { response in
            print(response)
            let status : String = "\(response.value(forKey: "status")!)"
            if (status == "true"){
                callParsObj.userLogin(email: "\(self.delegate.tempDetailsDict.value(forKey: "email")!)", password: "\(self.delegate.tempDetailsDict.value(forKey: "password")!)", onSuccess: {response in
                    print(response)
                    let Status: String = "\(response.value(forKey: "status")!)"
                    if (Status == "true"){
                        self.removeSpinnerView(self.child)
                        print(response.value(forKey: "result")!)
                        let dict: NSDictionary = response.value(forKey: "result") as! NSDictionary
                        UserDefaults.standard.set("\(dict.value(forKey: "user_id")!)", forKey: "user_id")
                        UserDefaultModule.shared.setLoginData(dict)
                        UserDefaultModule.shared.setNewSignup(value: "true")
                        self.delegate.languageAndCurrency()
                        Utility.shared.registerPushServices()
                        self.notificationSettings()
                    }
                    else {
                        self.removeSpinnerView(self.child)
                    }
                }, onFailure: {errorResponse in
                    self.removeSpinnerView(self.child)
                    print(errorResponse!)
                })
            }
            else {
                self.removeSpinnerView(self.child)
                let alert = UIAlertController(title: "Registration Failed", message: response.value(forKey: "message") as? String, preferredStyle: .alert)
                let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                }
                alert.addAction(action)
                self.present(alert, animated: true, completion: nil)
            }
        }, onFailure: {errorResponse in
            self.removeSpinnerView(self.child)
            print(errorResponse!)
        })
    }
    func notificationSettings(){
        let param = ["text_notification":"0",
        "push_notification":"1",
        "notification_messages": "1",
        "notification_reservation":"1",
        "email_reservation":"1",
        "user_id":UserDefaultModule.shared.getCurrentUserID()! as String]
                
        viewModel.setCheckBoxDetails(params: param, onSuccess: { (success) in
            print(success)
        }) { (fail) in
            print(fail)
        }
    }
}
extension UIToolbar {
    
    func ToolbarPiker(mySelect : Selector) -> UIToolbar {
        
        let toolBar = UIToolbar()
        
        toolBar.barStyle = UIBarStyle.default
        toolBar.isTranslucent = true
        toolBar.tintColor = UIColor.black
        toolBar.sizeToFit()
        
        let doneButton = UIBarButtonItem(title: "Done", style: UIBarButtonItem.Style.plain, target: self, action: mySelect)
        doneButton.setTitleTextAttributes([kCTForegroundColorAttributeName as NSAttributedString.Key: AppGreen], for: .normal)
        
        let spaceButton = UIBarButtonItem(barButtonSystemItem: UIBarButtonItem.SystemItem.flexibleSpace, target: nil, action: nil)
        
        toolBar.setItems([ spaceButton, doneButton], animated: false)
        toolBar.isUserInteractionEnabled = true
        
        return toolBar
    }
    
}
