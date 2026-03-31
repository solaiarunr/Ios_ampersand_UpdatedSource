//
//  editProfilePage.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 06/06/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import FirebaseAuthUI
import FirebasePhoneAuthUI
import PhoneNumberKit
import AVFoundation
import Alamofire

class editProfilePage: UIViewController,UITableViewDelegate,UITableViewDataSource,UITextFieldDelegate,UIPickerViewDataSource,UIPickerViewDelegate {
    
    @IBOutlet weak var editProfileTable: UITableView!
    @IBOutlet weak var headerNavigationView: UIView!
    var btn : UIButton!
    var infoBtn : UIButton!
    var profileDict = NSMutableDictionary ()
    var languageArray = NSMutableArray ()
    var commonLanguageStr = String()
    var datePicker = UIDatePicker()
    let genderInputView = UIView()
    let genderArray = NSMutableArray()
    let genderPicker = UIPickerView()
    let authUI = FUIAuth.defaultAuthUI()
    var adminDict = NSMutableDictionary()
    let child = SpinnerViewController()
    weak var delegate: CellDelegate?
    let imagePicker = UIImagePickerController()
    var date = ""
    var isDate = false
    var isFromList = false
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
  
    
    override func viewDidLoad() {
        super.viewDidLoad()
        //lanDict.addEntries(from: [self.profileDict.object(forKey: "languages") as AnyObject])
        self.headerNavigationView.elevationEffect()
        editProfileTable.contentInset = UIEdgeInsets(top: -1, left: 0, bottom: 0, right: 0)
        self.imagePicker.delegate = self
        genderPicker.dataSource = self
        genderPicker.delegate = self
        self.datePickerInputView()
        let providers: [FUIAuthProvider] = [
            FUIPhoneAuth(authUI:FUIAuth.defaultAuthUI()!),
        ]
        self.authUI?.providers = providers
        self.authUI?.delegate = self
        // Do any additional setup after loading the view.
        self.delegate = self
    }
    
    func loadData() {
        DispatchQueue.main.async {
            CallParsingFunction().getAdminDatas(onSuccess:
                {
                    response in
                    print(response)
                    self.adminDict.removeAllObjects()
                    self.adminDict.addEntries(from: response.object(forKey: "result") as! [AnyHashable : Any])
            }, onFailure: {errorResponse in
                //            Utility().stopAnimation(viewController: self)
                print(errorResponse ?? "Error")
//                Utility().stopAnimation(viewController: self)
            })
        }
    }
    @objc func getUserProfileData(){
        // Prepare params
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(UserDefaultModule().getCurrentUserID(), forKey: "user_id")
        
        let getsearchData = CallParsingFunction()
        Utility.shared.startAnimation(viewController: self)
        getsearchData.getUserProfileDetails(user_id: UserDefaultModule().getCurrentUserID()! as String, host_id: "", onSuccess:
            {
                response in
            Utility.shared.stopAnimation(viewController: self)
                print(response)
                self.profileDict.removeAllObjects()
                self.profileDict.addEntries(from: response.object(forKey: "result") as! [AnyHashable : Any])
                self.languageArray.add([self.profileDict.object(forKey: "languages")])
            
                print("self.profileDict:\(self.profileDict)")
                UserDefaultModule.shared.setLoginData(self.profileDict)

                if let languageArray = self.profileDict.object(forKey: "languages") as? [[String: String]] {
                    self.commonLanguageStr = ""
                    for language in languageArray {
                        if self.commonLanguageStr == "" {
                            self.commonLanguageStr = self.commonLanguageStr + "\(language["name"] ?? "")"
                        }
                        else {
                            self.commonLanguageStr = self.commonLanguageStr + ",\(language["name"] ?? "")"
                        }
                    }
                }
                print(self.commonLanguageStr)
//                Utility().stopAnimation(viewController: self)
                self.editProfileTable.reloadData()
        }, onFailure: {errorResponse in
            Utility.shared.stopAnimation(viewController: self)
            //            Utility().stopAnimation(viewController: self)
            print(errorResponse ?? "Error")
        })
    }

    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    func configUI() {
        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "camera_icon", isLeft: false, vc: self, transparantView: false)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        
        self.registerTableViewCell()
    }
    
    func registerTableViewCell() {
        self.editProfileTable.register(UINib(nibName: "ProfileCell", bundle: nil), forCellReuseIdentifier: "ProfileCell")
        self.editProfileTable.register(UINib(nibName: "EditProfileImageCell", bundle: nil), forCellReuseIdentifier: "EditProfileImageCell")
        self.editProfileTable.register(UINib(nibName: "EditAboutCell", bundle: nil), forCellReuseIdentifier: "EditAboutCell")
        self.editProfileTable.register(UINib(nibName: "PrivateDetailsCell", bundle: nil), forCellReuseIdentifier: "PrivateDetailsCell")
        self.editProfileTable.register(UINib(nibName: "OptionalDetailsCell", bundle: nil), forCellReuseIdentifier: "OptionalDetailsCell")
    }
    func moveToCamera() {
        DispatchQueue.main.async {
            self.imagePicker.allowsEditing = false
            self.imagePicker.sourceType = .camera
            self.imagePicker.modalPresentationStyle = .fullScreen
            self.navigationController?.present(self.imagePicker, animated: true, completion: nil)
        }
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 0 {
                if self.isFromList {
                    appDelegate.addingElementsToObjects()
                    appDelegate.settingRootViewControllerFunction(4)
                }
                else {
                    self.navigationController?.popViewController(animated: true)
                }
            }
            else {
                let alertController = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
                let camera = UIAlertAction(title: (Utility().language().value(forKey: "camera") as? String ?? ""), style: .default) { (action) in
                    if AVCaptureDevice.authorizationStatus(for: .video) ==  .authorized {
                        //already authorized
                        self.moveToCamera()
                    } else {
                        AVCaptureDevice.requestAccess(for: .video, completionHandler: { (granted: Bool) in
                            if granted {
                                //access allowed
                                self.moveToCamera()
                            } else {
                                //access denied
                                DispatchQueue.main.async {
                                     self.cameraPermissionAlert()
                                }
                            }
                        })
                    }
                }
                let gallery = UIAlertAction(title: (Utility().language().value(forKey: "gallery") as? String ?? ""), style: .default)
                {
                    (action) in
                    self.imagePicker.allowsEditing = false
                    self.imagePicker.sourceType = .photoLibrary
                    self.imagePicker.modalPresentationStyle = .fullScreen
                    self.navigationController?.present(self.imagePicker, animated: true, completion: nil)
                }
                
                let cancel = UIAlertAction(title:(Utility().language().value(forKey: "cancel") as? String ?? ""), style: .cancel)
                alertController.addAction(camera)
                alertController.addAction(gallery)
                alertController.addAction(cancel)
                self.present(alertController, animated: true, completion: nil)
            }
        }
    }
    func cameraPermissionAlert() {
        let alert = UIAlertController(
            title: "",
            message: Utility().language().value(forKey: "camera_permission") as? String ?? "",
            preferredStyle: UIAlertController.Style.alert
        )
        alert.addAction(UIAlertAction(title: Utility().language().value(forKey: "cancel") as? String ?? "", style: .default, handler: nil))
        alert.addAction(UIAlertAction(title: Utility().language().value(forKey: "setting") as? String ?? "", style: .cancel, handler: { (alert) -> Void in
            UIApplication.shared.open(URL(string: UIApplication.openSettingsURLString)!, options: [:], completionHandler: nil)
        }))
        present(alert, animated: true, completion: nil)
    }
    func datePickerInputView()
    {
        
        genderInputView.frame = CGRect(x: 0, y: FULL_HEIGHT-200, width: FULL_WIDTH, height: 200)
        
        genderPicker.frame = CGRect(x: 0, y: 0, width: FULL_WIDTH, height: 200)
        
        genderInputView.addSubview(genderPicker)
        
        genderArray.add("Male")
        genderArray.add("Female")
        genderArray.add("Others")
        genderPicker.reloadAllComponents()
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "dd-MM-yyyy"
        //datePickerView.text = dateFormatter.stringFromDate(sender.date)
        
    }
        @objc func datepickerChanged(datePicker: UIDatePicker){
            
            let dateFormatter = DateFormatter()
            dateFormatter.dateFormat = "dd/MM/yyyy"
            
            print(datePicker.date)
    //        let showDate = dateFormatter.date(from: "\(self.birthdayDateTF.text!)")
            let inputFormatter = DateFormatter()
            inputFormatter.dateFormat = "MM-dd-yyyy"
            self.date = "\(inputFormatter.string(from: datePicker.date))"
            isDate = true
    //        self.view.endEditing(true)
            
        }
    @IBAction func closeBtnTapped(_ sender: Any)
    {
        if self.isFromList {
            appDelegate.addingElementsToObjects()
            appDelegate.settingRootViewControllerFunction(4)
        }
        else {
            self.navigationController?.popViewController(animated: true)
        }    }
    
    @IBAction func profileSaveBtnTapped(_ sender: Any) {
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int
    {
        if section == 0 {
            return 2
        }
        return 1;
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if section == 0 {
            return 1
        }else if section == 2{
            return 0
        }
        return 50
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if section == 1 || section == 3 || section == 4 /*|| section == 5*/{
            let headerView = UIView.init(frame: CGRect.init(x: 0, y: 0, width: tableView.frame.width, height: 50))
            headerView.backgroundColor = .clear
            let btn = UIButton()
            btn.frame = CGRect.init(x: 15, y: 0, width: tableView.frame.width - 30, height: 50)
            btn.titleLabel?.font = fontRegular18
            btn.isUserInteractionEnabled = false
            btn.contentHorizontalAlignment = .leading

            //            btn.titleLabel?.textColor = UIColor(named: "third_text")
            if section == 1 {
                btn.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .leading, title: "account_verify")
            }
            else if section == 3{
                btn.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .leading, title: "private_details")
               
//            }else if section == 4{
//                btn.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .leading, title: "optional_details")
            }else if section == 4{
//                btn.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular18, align: .leading, title: "bank_details")
                btn.config(color: UIColor(named: "TitleColor") ?? .white,font: fontRegular18,align: .leading,
                           title: "bank_details")
                
                // Info button next to the title
//                let infoBtn = UIButton(type: .system)
//                infoBtn.frame = CGRect(x: btn.frame.minX + 130, y: btn.frame.minY + 15, width: 20, height: 20)
//                infoBtn.backgroundColor = .white
//                infoBtn.setImage(UIImage(named: "questionmark"), for: .normal)
//                infoBtn.tintColor = UIColor(named: "TitleColor") ?? .black
//                infoBtn.imageView?.contentMode = .scaleAspectFit
//                infoBtn.addTarget(self, action: #selector(showTextView), for: .touchUpInside)
//                headerView.addSubview(infoBtn)
            
                let btn = UIButton(type: .system)
                btn.setTitle("Section Title", for: .normal)
                btn.frame = CGRect(x: 16, y: 10, width: 100, height: 30)
                headerView.addSubview(btn)
                
                let infoBtn = UIButton(type: .system)
                infoBtn.frame = CGRect(x: btn.frame.maxX + 30, y: btn.frame.minY, width: btn.frame.height, height: btn.frame.height)
                infoBtn.imageEdgeInsets = UIEdgeInsets(top: 5, left: 0, bottom: 5, right: 0)
                infoBtn.backgroundColor = .clear
                infoBtn.setImage(UIImage(named: "questionmark"), for: .normal)
                infoBtn.tintColor = UIColor(named: "TitleColor") ?? .black
                infoBtn.imageView?.contentMode = .scaleAspectFit
                infoBtn.addTarget(self, action: #selector(showTextView(_:)), for: .touchUpInside)
                
                headerView.addSubview(infoBtn)
                infoBtn.tag = 555 // So we can access it later to position the view
                
            }
            headerView.addSubview(btn)
            return headerView
        }
        return nil
    }
    @objc func showTextView(_ sender: UIButton) {
        // Avoid duplicate view
        if self.view.viewWithTag(999) != nil {
            return
        }
     
        // Get button's position relative to the main view
        guard let buttonSuperview = sender.superview else { return }
        let buttonFrameInView = sender.convert(sender.bounds, to: self.view)
     
        // Background view to detect taps outside
        let backgroundView = UIView(frame: self.view.bounds)
        backgroundView.backgroundColor = UIColor.clear
        backgroundView.tag = 999
     
        // Info text view
        let textView = UITextView()
        textView.backgroundColor = UIColor(named: "AppColor") ?? .darkGray
        textView.textColor = .white
        textView.font = UIFont.systemFont(ofSize: 12)
        textView.text = "Lender payouts are processed within 48 hours of completed transactions. To receive your payouts, enter the selected bank name and account details correctly."
        textView.isEditable = false
        textView.isSelectable = false
        textView.layer.cornerRadius = 6
        textView.layer.borderWidth = 0
        textView.textContainerInset = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
     
        // Set frame just below the button
        let margin: CGFloat = 30
        let width = self.view.frame.width - 2 * margin
        let height: CGFloat = 70
        let yPos = buttonFrameInView.maxY + 5
        textView.frame = CGRect(x: margin, y: yPos, width: width, height: height)
     
        // Add tap gesture to dismiss
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTapOutsideTextView(_:)))
        backgroundView.addGestureRecognizer(tapGesture)
     
        backgroundView.addSubview(textView)
        self.view.addSubview(backgroundView)
    }
    @objc func handleTapOutsideTextView(_ sender: UITapGestureRecognizer) {
        if let backgroundView = self.view.viewWithTag(999) {
            let location = sender.location(in: backgroundView)
            for subview in backgroundView.subviews {
                if subview is UITextView && subview.frame.contains(location) {
                    return // Tap was inside the text view, do nothing
                }
            }
            backgroundView.removeFromSuperview()
        }
    }
     
//    @objc func showTextView() {
//        if self.view.viewWithTag(999) != nil {
//            return
//        }
//        let backgroundView = UIView(frame: self.view.bounds)
//        backgroundView.backgroundColor = UIColor.clear
//        backgroundView.tag = 999
//        
//        let textView = UITextView()
//        textView.frame = CGRect(x:30, y: 480 ,width: backgroundView.frame.width - 60, height: 75)
//        textView.backgroundColor = UIColor(named: "AppColor") ?? .darkGray
//        textView.textColor = .white
//        textView.font = UIFont.systemFont(ofSize: 14)
//        textView.text = "Lender payouts are processed within 48 hours of completed transactions. To receive your payouts, enter the selected bank name and account details correctly."
//        textView.isEditable = false
//        textView.isSelectable = false
//        textView.layer.borderWidth = 1
//        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTapOutsideTextView(_:)))
//        backgroundView.addGestureRecognizer(tapGesture)
//        
//        backgroundView.addSubview(textView)
//        self.view.addSubview(backgroundView)
//    }
//
//    @objc func handleTapOutsideTextView(_ sender: UITapGestureRecognizer) {
//        if let backgroundView = self.view.viewWithTag(999) {
//            let location = sender.location(in: backgroundView)
//            for subview in backgroundView.subviews {
//                if subview is UITextView && subview.frame.contains(location) {
//                    return
//                }
//            }
//            backgroundView.removeFromSuperview()
//        }
//    }
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat
    {
        if indexPath.section == 1 {
            return 60
        } /*else if indexPath.section == 2 {
            return 550
        }*/
        return UITableView.automaticDimension
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 5
//        return 4
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell
    {
        if indexPath.section == 0 {
            if indexPath.row == 0 {
                let cell = tableView.dequeueReusableCell(withIdentifier: "EditProfileImageCell") as! EditProfileImageCell
                cell.profileImageView.image = nil
                cell.profileImageView.isUserInteractionEnabled = true
                cell.profileImageView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapimage(gesture:))))
                cell.editNameButton.tag = indexPath.row
                cell.editNameButton.addTarget(self, action: #selector(self.editBtnAct(_:)), for: .touchUpInside)
                cell.loadData(self.profileDict)
                return cell
            }
            else {
                let cell = tableView.dequeueReusableCell(withIdentifier: "EditAboutCell") as! EditAboutCell
                cell.editAboutButton.tag = indexPath.row
                cell.editAboutButton.addTarget(self, action: #selector(self.editBtnAct(_:)), for: .touchUpInside)
                cell.loadData(self.profileDict)
                return cell
            }
        }
        else if indexPath.section == 1 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ProfileCell") as! ProfileCell
            cell.nextBtn.addTarget(self, action: #selector(self.nextBtnAct(_:)), for: .touchUpInside)
            return cell
        }
        else if indexPath.section == 2 { // newly added
            let cell = tableView.dequeueReusableCell(withIdentifier: "PrivateDetailsCell") as! PrivateDetailsCell
            /*let phoneGesture = UITapGestureRecognizer(target: self, action: #selector(self.privateDetailsViewGesture))
            cell.mobileNoWholeView.addGestureRecognizer(phoneGesture)*/
            cell.loadData(self.profileDict,isVerify: true)
            if let mail_verify_status = profileDict.value(forKey: "email_verified") as? String {
                if mail_verify_status != "true" {
                    cell.resendButton.isHidden = false
                    cell.emailVerifyImageView.isHidden = true
                    cell.resendButton.addTarget(self, action: #selector(self.resendMailButtonAct(_:)), for: .touchUpInside)
                }
            }
            return cell
        }
        else if indexPath.section == 3/*indexPath.section == 2*/{
            let cell = tableView.dequeueReusableCell(withIdentifier: "PrivateDetailsCell") as! PrivateDetailsCell
            
            let toolBar = UIToolbar().ToolbarPikerSelect(mySelect: #selector(self.dismissPicker))
            cell.genderTextField.inputAccessoryView = toolBar
            cell.genderTextField.inputView = genderInputView
            
            self.datePicker.datePickerMode = .date
                    if #available(iOS 13.4, *) {
                        self.datePicker.preferredDatePickerStyle = .wheels
                    } else {
                        // Fallback on earlier versions
                    }

            cell.residenceButton.addTarget(self, action: #selector(self.residenceButtonAct(_:)), for: .touchUpInside)
            
            if let adress_status = self.profileDict.value(forKey: "shipping_address") as? NSDictionary {
                cell.separateView.isHidden = false

                if adress_status.value(forKey: "city") as? String ?? "" == ""{
                    cell.residenceLabel.isHidden = true
                }else{
                    cell.residenceLabel.isHidden = false
                    cell.residenceLabel.text = "\(adress_status.value(forKey: "address_two") as? String ?? "")" + ", " + "\(adress_status.value(forKey: "city") as? String ?? "")"
                }
            }
            
            cell.birthDateTextField.inputAccessoryView = toolBar
            cell.birthDateTextField.inputView = datePicker
            //self.datePicker.date = Calendar.current.date(byAdding: .year, value: -18, to: Date())!
            self.datePicker.date = Utility.calendar.date(byAdding: .year, value: -18, to: Date())!
            
            self.datePicker.addTarget(self, action: #selector(datepickerChanged(datePicker:)), for: .valueChanged)
            let phoneGesture = UITapGestureRecognizer(target: self, action: #selector(self.privateDetailsViewGesture))
            cell.phoneTextField.addGestureRecognizer(phoneGesture)
            cell.loadData(self.profileDict)
            /*if let mail_verify_status = profileDict.value(forKey: "email_verified") as? String {
                if mail_verify_status != "true" {
                    cell.resendButton.isHidden = false
                    cell.emailVerifyImageView.isHidden = true
                    cell.resendButton.addTarget(self, action: #selector(self.resendMailButtonAct(_:)), for: .touchUpInside)
                }
            }*/
            return cell
//        }
//        else if indexPath.section == 4/*indexPath.section == 3*/{
//            let cell = tableView.dequeueReusableCell(withIdentifier: "OptionalDetailsCell") as! OptionalDetailsCell
//            cell.emergencyContactButton.addTarget(self, action: #selector(self.emergencyButtonAct(_:)), for: .touchUpInside)
//            cell.residenceButton.addTarget(self, action: #selector(self.residenceButtonAct(_:)), for: .touchUpInside)
//            
//            cell.loadData(self.profileDict, index: indexPath)
//            
//            cell.locationButton.addTarget(self, action: #selector(self.optionalButtonAct(_:)), for: .touchUpInside)
//            cell.schoolButton.addTarget(self, action: #selector(self.optionalButtonAct(_:)), for: .touchUpInside)
//            cell.workButton.addTarget(self, action: #selector(self.optionalButtonAct(_:)), for: .touchUpInside)
//            cell.languageButton.addTarget(self, action: #selector(self.optionalButtonAct(_:)), for: .touchUpInside)
//            cell.timeZoneButton.addTarget(self, action: #selector(self.optionalButtonAct(_:)), for: .touchUpInside)
//            
//            return cell
//        }else if indexPath.section == 5/*indexPath.section == 4*/{
//            let cell = tableView.dequeueReusableCell(withIdentifier: "OptionalDetailsCell") as! OptionalDetailsCell
//            cell.emergencyContactButton.isHidden = true
//            cell.loadData(self.profileDict, index: indexPath)
//            cell.workButton.addTarget(self, action: #selector(self.optionalButtonAct1(_:)), for: .touchUpInside)
//            cell.schoolButton.addTarget(self, action: #selector(self.optionalButtonAct1(_:)), for: .touchUpInside)
//            cell.languageButton.addTarget(self, action: #selector(self.optionalButtonAct1(_:)), for: .touchUpInside)
//            
//            return cell
        }else{
            let cell = tableView.dequeueReusableCell(withIdentifier: "OptionalDetailsCell") as! OptionalDetailsCell
            cell.emergencyContactButton.isHidden = true
            cell.payoutPrefer(self.profileDict)
            cell.workButton.addTarget(self, action: #selector(self.optionalButtonAct1(_:)), for: .touchUpInside)
//            cell.schoolButton.addTarget(self, action: #selector(cell.dropDownBtnAct), for: .touchUpInside)
            cell.languageButton.addTarget(self, action: #selector(self.optionalButtonAct1(_:)), for: .touchUpInside)
            cell.onTapbutton = { [weak self] in
                        self?.navigateToAnotherViewController()
                    }
            return cell
        }
    }
    func navigateToAnotherViewController() {
        let vc = Bankpageview()
        vc.delegate = self
        vc.modalPresentationStyle = .overCurrentContext
        vc.modalTransitionStyle = .crossDissolve
        self.present(vc, animated: true)
    }
    
    @objc func tapimage(gesture: UITapGestureRecognizer) {
        let alertController = UIAlertController(title: nil, message: nil, preferredStyle: .actionSheet)
        let camera = UIAlertAction(title: (Utility().language().value(forKey: "camera") as? String ?? ""), style: .default) { (action) in
            if AVCaptureDevice.authorizationStatus(for: .video) ==  .authorized {
                //already authorized
                self.moveToCamera()
            } else {
                AVCaptureDevice.requestAccess(for: .video, completionHandler: { (granted: Bool) in
                    if granted {
                        //access allowed
                        self.moveToCamera()
                    } else {
                        //access denied
                        DispatchQueue.main.async {
                             self.cameraPermissionAlert()
                        }
                    }
                })
            }
        }
        let gallery = UIAlertAction(title: (Utility().language().value(forKey: "gallery") as? String ?? ""), style: .default)
        {
            (action) in
            self.imagePicker.allowsEditing = false
            self.imagePicker.sourceType = .photoLibrary
            self.imagePicker.modalPresentationStyle = .fullScreen
            self.navigationController?.present(self.imagePicker, animated: true, completion: nil)
        }
        
        let cancel = UIAlertAction(title:(Utility().language().value(forKey: "cancel") as? String ?? ""), style: .cancel)
        alertController.addAction(camera)
        alertController.addAction(gallery)
        alertController.addAction(cancel)
        self.present(alertController, animated: true, completion: nil)

    }
    @objc func resendMailButtonAct(_ sender: UIButton) {
        let viewModel = SettingViewModel()
        self.createSpinnerView(child)
        viewModel.EmailVerification(user_id: "\((UserDefaultModule().getCurrentUserID()!))", onSuccess: { (success) in
            self.removeSpinnerView(self.child)
            self.view.makeToast(viewModel.settingData?.result ?? "")
            print(success)
        }) { (failure) in
            self.removeSpinnerView(self.child)
            print(failure)
        }
    }
    @objc func optionalButtonAct1(_ sender: UIButton) {
        if sender.tag == 1 || sender.tag == 2 || sender.tag == 3 {
            let pageObj = About_me()
            if sender.tag == 1 {
                pageObj.viewType = "bank_code"
            }
            else if sender.tag == 2 {
                pageObj.viewType = "account_name"
                pageObj.profileDict = self.profileDict
                pageObj.adminDict = self.adminDict
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
            else if sender.tag == 3 {
                pageObj.viewType = "account_number"
                pageObj.profileDict = self.profileDict
                pageObj.adminDict = self.adminDict
                self.navigationController?.pushViewController(pageObj, animated: true)
            }
           
        }
        
    }
    @objc func optionalButtonAct(_ sender: UIButton) {
        if sender.tag == 0 || sender.tag == 1 || sender.tag == 2 || sender.tag == 4{
            let pageObj = About_me()
            if sender.tag == 0 {
                pageObj.viewType = "location"
            }
            else if sender.tag == 1 {
                pageObj.viewType = "school"
            }
            else if sender.tag == 2 {
                pageObj.viewType = "work"
            }
            else if sender.tag == 4 {
                pageObj.viewType = "time_zone"
                if let timeZoneDict = profileDict.object(forKey: "timezone") as? Dictionary<String, Any> {
                    pageObj.selectedTimeZone = timeZoneDict["time_zone"] as? String ?? ""
                }
            }
            pageObj.profileDict = self.profileDict
            pageObj.adminDict = self.adminDict
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else if sender.tag == 3 {
            let pageObj = StripeCountryViewController()
            pageObj.isStripe = 1
            pageObj.adminDict = self.adminDict
            
            pageObj.selectedLanguagee = commonLanguageStr.components(separatedBy: ",")
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        else if sender.tag == 4 {
            let pageObj = StripeCountryViewController()
            pageObj.isStripe = 2
            pageObj.adminDict = self.adminDict
            if let timeZoneDict = profileDict.object(forKey: "timezone") as? Dictionary<String, Any> {
                pageObj.selectedTimeZone = timeZoneDict["time_zone"] as? String ?? ""
            }
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
        
    }
   
    @objc func privateDetailsViewGesture(_ sender: UITapGestureRecognizer? = nil) {
        if (sender?.view) != nil {
            let phoneProvider = FUIAuth.defaultAuthUI()?.providers.first as! FUIPhoneAuth
            phoneProvider.defaultCountryCode = "PH"
//              phoneProvider.defaultCountryCode = "SE"
//            phoneProvider.defaultNationalNumber = "+63"
//            phoneProvider.defaultCountry = "PH"
//            phoneProvider.countryCodes = ["PH"]
            phoneProvider.signIn(withPresenting: self, phoneNumber: nil)
        }
    }
    @objc func editBtnAct(_ sender: UIButton) {
        let pageObj = About_me()
        if sender.tag == 0 {
            pageObj.viewType = "edit_name"
        }
        else {
            pageObj.viewType = "edit_about"
        }
        pageObj.profileDict = self.profileDict
        self.navigationController?.pushViewController(pageObj, animated: true)
        //        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    @objc func nextBtnAct(_ sender: UIButton) {
        let pageObj = VerifyProfilePage()
        pageObj.verifiedprofile =  self.profileDict.value(forKey: "profile_verified") as? String ?? ""
        if self.profileDict.value(forKey: "profile_verified") as? String ?? "" != "false"  && self.profileDict.value(forKey: "profile_verified") as? String ?? "" != "reject" {
            if let adress_status = self.profileDict.value(forKey: "documents") as? [String] {
                print("adress_status : \(adress_status)")
                pageObj.imagearray = adress_status
            }
        }
        self.navigationController?.pushViewController(pageObj, animated: true)
        
    }
    
    @objc func emergencyButtonAct(_ sender: UIButton) {
        let pageObj = EmergencyContactPage()
        pageObj.profileDict = self.profileDict.value(forKey: "emergency_contact") as! NSDictionary
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    @objc func residenceButtonAct(_ sender: UIButton) {
        let pageObj = ResidenceAddressPage()
        pageObj.profileDict = self.profileDict.value(forKey: "shipping_address") as! NSDictionary
//        DispatchQueue.main.async {
            pageObj.adminDict = self.adminDict
//        }
        self.navigationController?.pushViewController(pageObj, animated: true)
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath)
    {}
    
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
        self.configUI()
        self.loadData()
        
        getUserProfileData()
    }
    
    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        textField.resignFirstResponder()
        return true
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
//        if textField.keyboardType != .numberPad {
//            for scalar in string.unicodeScalars {
//                if scalar.properties.isEmoji {
//                    return false
//                }
//            }
//        }
        return true
    }
    func textFieldDidEndEditing(_ textField: UITextField)
    {
        var tableFrame : CGRect = editProfileTable.frame
        tableFrame.size.height = FULL_HEIGHT-64;
        editProfileTable.frame = tableFrame
    }

    //set lable height depends an String value
    func rectForText(text: String, font: UIFont, maxSize: CGSize) -> CGSize
    {
        let attrString = NSAttributedString.init(string: text, attributes: [NSAttributedString.Key.font:font])
        let rect = attrString.boundingRect(with: maxSize, options: NSStringDrawingOptions.usesLineFragmentOrigin, context: nil)
        let size = CGSize(width: rect.size.width, height: rect.size.height)
        return size
    }
    @objc func dismissPicker() {
        view.endEditing(true)
        guard !self.date.isEmpty else{return}
        let gender = profileDict.object(forKey: "gender") as? String ?? ""
        let dob = profileDict.object(forKey: "date_of_birth") as? String ?? ""
        var param = Parameters()
        if isDate {
            param["date_of_birth"] = self.date
        }
        else {
            param["gender"] = self.date
        }
//        print("Self.date : \(self.date) | \(dob) | \(gender)")
        if isDate && self.date != dob{
            updateGender_Dob(param)
        }else if !isDate && self.date != gender{
            updateGender_Dob(param)
        }
//        if self.date != gender || self.date != dob{
//            CallParsingFunction().editProfileData(param: param, onSuccess: { (response) in
//                print(response)
//                self.getUserProfileData()
//            }) { (error) in
//                
//            }
//        }
    }
    private func updateGender_Dob(_ param: Parameters){
        print("updateTriggered")
        CallParsingFunction().editProfileData(param: param, onSuccess: { (response) in
            print(response)
            self.getUserProfileData()
        }) { (error) in
            
        }
    }
    
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1;
    }
    
    func pickerView( _ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return genderArray.count
    }
    
    func pickerView( _ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String?
    {
        return genderArray[row] as? String
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
        self.date = genderArray[row] as? String ?? ""
        isDate = false
    }
    
    //    // returns the number of 'columns' to display.
    //    func numberOfComponentsInPickerView(pickerView: UIPickerView!) -> Int{
    //        return 1
    //    }
    //
    //    // returns the # of rows in each component..
    //    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int{
    //        return genderArray.count
    //    }
    //
    //    func pickerView(pickerView: UIPickerView!, titleForRow row: Int, forComponent component: Int) -> String! {
    //        return genderArray[row]
    //    }
    //
    //    func pickerView(pickerView: UIPickerView!, didSelectRow row: Int, inComponent component: Int)
    //    {
    //        //genderTextField.text = "\(genderArray[row])"
    //
    //    }
    
    
}
extension editProfilePage:UIImagePickerControllerDelegate,UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let pickedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            let imageView = UIImageView()
            imageView.image = pickedImage
            let imageData = pickedImage.jpegData(compressionQuality: 0)! as Data
            self.createSpinnerView(child)
            UploadServices().uploadProfilePic(profileimage: imageData , user_id: UserDefaultModule().getCurrentUserID()! as String, type: "user", imagecount: "", documentType: "") { (response) in
                print(response)
                if (response["status"] as? String ?? "") == "false" {
                    self.removeSpinnerView(self.child)
                    let alert = UIAlertController(title: nil, message: response["message"] as? String ?? "", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                }
                else {
                    let res = response["result"] as! Dictionary<String, String>
//                    let imageName = (res["image"] as? String ?? "")
                    let imageName = (res["name"] ?? "")
                    var param = Parameters()
                    param["user_id"] = UserDefaultModule().getCurrentUserID()! as String
                    param["user_image"] = imageName
                    CallParsingFunction().editProfileImageData(param: param, onSuccess: { (response) in
                        print(response)
                        self.removeSpinnerView(self.child)
                        if (response["status"] as? String ?? "false") == "false" {
                            let alert = UIAlertController(title: nil, message: (response["message"] as? String ?? ""), preferredStyle: .alert)
                            alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
                            self.present(alert, animated: true, completion: nil)
                        }
                        else {
                            self.getUserProfileData()
                        }
                        
                    }) { (error) in
                        self.removeSpinnerView(self.child)
                    }
                }
            }
            self.navigationController?.dismiss(animated: true, completion: nil)
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        self.navigationController?.dismiss(animated: true, completion: nil)
    }
}
extension UIToolbar {
    
    func ToolbarPikerSelect(mySelect : Selector) -> UIToolbar {
        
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
extension editProfilePage: FUIAuthDelegate {
    func authUI(_ authUI: FUIAuth, didSignInWith authDataResult: AuthDataResult?, error: Error?) {
        print(error?.localizedDescription ?? "")
        if error == nil {
            print(authDataResult?.user.phoneNumber ?? "")
            
            let phoneNumberKit = PhoneNumberKit()
            do {
                let phoneNumbers = try phoneNumberKit.parse(authDataResult?.user.phoneNumber ?? "")
                var param = Parameters()
                
                var phonenumbernew = "\("+")\(phoneNumbers.countryCode)\(phoneNumbers.nationalNumber)"
                
               // param["phone"] = phoneNumbers.nationalNumber
                param["phone"] = phonenumbernew
                param["countrycode"] = phoneNumbers.countryCode
                param["phone_verified"] = "1"
                
                CallParsingFunction().editProfileData(param: param, onSuccess: { (response) in
                    print(response)
                    if (response["status"] as? String ?? "false") == "false" {
                        self.removeSpinnerView(self.child)
                        let alert = UIAlertController(title: nil, message: (response["message"] as? String ?? ""), preferredStyle: .alert)
                        alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
                        self.present(alert, animated: true, completion: nil)
                    }
                    else {
                        self.getUserProfileData()
                    }
                    
                }) { (error) in
                    
                }
            }
            catch {
                print("Generic parser error")
            }
        }
        else {
        }
    }
    
    func authUI(_ authUI: FUIAuth, didFinish operation: FUIAccountSettingsOperationType, error: Error?) {
        print(error?.localizedDescription ?? "")
    }
}
extension editProfilePage : CellDelegate{
    func didTapButtonInCell() {
        getUserProfileData()
        self.editProfileTable.reloadData()
    }
    
//    func didTapCell(_ cell: UITableViewCell) {
//        print("didTapCell,editProfilePage")
//        let Bankpage = Bankpageview()
//        Bankpage.modalPresentationStyle = .overCurrentContext
//        self.present(Bankpage, animated: true, completion: nil)
//    }
    
}
