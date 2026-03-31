//
//  VerifyProfilePage.swift
//  AirFinch_Swift
//
//  Created by Sivakumar's MacBook Pro on 07/09/23.
//  Copyright © 2023 BTMani. All rights reserved.
//

import UIKit
import AVFoundation
import MobileCoreServices
import PhotosUI
import ImageSlideshow


class VerifyProfilePage: UIViewController {
    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var submitBtn: UIButton!
        
    let child = SpinnerViewController()
    var slideshowTransitioningDelegate: ZoomAnimatedTransitioningDelegate? = nil
    let imagePicker = UIImagePickerController()
    var verifiedprofile = ""
    var id = 0
    var imagearray:[String] = ["", "", ""]
    override func viewDidLoad() {
        super.viewDidLoad()
    }

    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.setNavigationBarHidden(false, animated: false)
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: "Verify Your Profile", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        
        self.configUI()
        
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .default
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    func configUI() {
        
        self.tableView.delegate = self
        self.tableView.dataSource = self
        self.tableView.register(UINib(nibName: "VerifyProfileheaderCell", bundle: nil), forCellReuseIdentifier: "VerifyProfileheaderCell")
        self.tableView.register(UINib(nibName: "VerifyCell", bundle: nil), forCellReuseIdentifier: "VerifyCell")
        self.tableView.reloadData()
        self.imagePicker.delegate = self
        self.submitBtn.cornerMiniumRadius()
        self.submitBtn.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "submit")
        self.submitBtn.backgroundColor = UIColor(named: "AppColor") ?? .white
        if self.verifiedprofile == "false" || self.verifiedprofile == "reject" {
            self.submitBtn.isHidden = false
        }else {
            self.submitBtn.isHidden = true
        }
        
        if self.imagearray.count == 0 {
            self.imagearray = ["", "", ""]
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
    
    
    @IBAction func submitBtnTapped(_ sender: Any) {
        if self.imagearray[0] != "" {
            self.loadData()
        }else {
//            "please upload your identity ID"
            let alert = UIAlertController(title: "", message: "please upload your identification documents.", preferredStyle: .alert)
            let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
            }
            alert.addAction(action)
            self.present(alert, animated: true, completion: nil)
        }
        
    }
    func loadData() {
        self.createSpinnerView(child)
        let encodedData = try! JSONEncoder().encode(self.imagearray)
            let jsonString = String(data: encodedData,
                                    encoding: .utf8)
        let newString = (jsonString! as NSString).replacingOccurrences(of: "\\", with: "")
        print("varientstring: \(String(describing: newString))")
        let callParsObj = CallParsingFunction()
        let Dict = NSMutableDictionary()
        Dict.setValue(UserDefaultModule().getCurrentUserID()! as String, forKey: "user_id")
        Dict.setValue(newString, forKey: "documents")
        callParsObj.uploaduserDocument(params: Dict, onSuccess: { response in
            print(response)
            let status : String = "\(response.value(forKey: "status")!)"
            if (status == "true"){
                self.removeSpinnerView(self.child)
                let alert = UIAlertController(title: "", message: "Profile verification request submitted.", preferredStyle: .alert)
                let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                    let pageObj = ProfilePage()
                    pageObj.viewType = "profile"
                    self.navigationController?.pushViewController(pageObj, animated: true)
                }
                alert.addAction(action)
                self.present(alert, animated: true, completion: nil)
            }
            else {
                self.removeSpinnerView(self.child)
                let alert = UIAlertController(title: "", message: response.value(forKey: "message") as? String, preferredStyle: .alert)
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
}

extension VerifyProfilePage : UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return 4
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "VerifyProfileheaderCell") as! VerifyProfileheaderCell
            if self.verifiedprofile == "false" || self.verifiedprofile == "reject" {
                let myString = "Status : Not Verified"
                let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: myString)
                attributedString.setColorForText(textForAttribute: "Status :", withColor: UIColor(named: "TitleColor") ?? .white)
                attributedString.setColorForText(textForAttribute: "Not Verified", withColor: UIColor.red)
                cell.statusLbl.attributedText = attributedString
            }else if self.verifiedprofile == "true" {
                let myString = "Status : Identity Verified"
                let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: myString)
                attributedString.setColorForText(textForAttribute: "Status :", withColor: UIColor(named: "TitleColor") ?? .white)
                attributedString.setColorForText(textForAttribute: "Identity Verified", withColor: UIColor(named: "verify_color") ?? .white)
                cell.statusLbl.attributedText = attributedString
            }else {
                let myString = "Status : Pending Verification"
                let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: myString)
                attributedString.setColorForText(textForAttribute: "Status :", withColor: UIColor(named: "TitleColor") ?? .white)
                attributedString.setColorForText(textForAttribute: "Pending Verification", withColor: UIColor.red)
                cell.statusLbl.attributedText = attributedString
            }
            
            return cell
        }else {
            let cell = tableView.dequeueReusableCell(withIdentifier: "VerifyCell") as! VerifyCell
            cell.headerLbl1.tag = indexPath.row
            cell.headerLbl1.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapLabel(gesture:))))
            cell.pdfView.tag = indexPath.row
            cell.pdfView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapfullimage(gesture:))))
            cell.closeimage.tag = indexPath.row
            cell.closeimage.isUserInteractionEnabled = true
            cell.closeimage.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapimage(gesture:))))
            cell.separatorView.isHidden = false
            if self.verifiedprofile == "false" || self.verifiedprofile == "reject" {
                cell.uploadBtn.isHidden = false
                cell.closeimage.isHidden = false
            }else {
                cell.uploadBtn.isHidden = true
                cell.closeimage.isHidden = true
            }
            
            if indexPath.row == 1 {
                cell.headerLbl1.isUserInteractionEnabled = false
                cell.uploadLbl.imageWithText(imageName1: "profile_verify_upload", imageName2: "", text:" Upload ID")
                /*if self.imagearray.count != 0  {*/
                if !self.imagearray.isEmpty{ // Munish
                    if self.imagearray[0] != "" {
                        cell.pdfView.isHidden = false
                        cell.nameLbl.text = self.imagearray[indexPath.row - 1]
                    }else {
                        cell.pdfView.isHidden = true
                    }
                        
                }else {
                    cell.pdfView.isHidden = true
                }
                cell.uploadBtn.tag = indexPath.row
                cell.uploadBtn.addTarget(self, action: #selector(uploadButtonAct), for: .touchUpInside)
                cell.headerLbl1.imageWithText(imageName1: "profile_verify1", imageName2: "", text:" Verify your identity by uploading a valid ID")
                cell.headerLbl2.text = "Driver's Licence, Passport, UMID Card, PhilHealth ID, etc."
            }else if indexPath.row == 2 {
                cell.visibleLbl.text = "We may ask for a selfie with your ID as an additional proof of your identify in cases where your account was reported as fraud, suspicious, etc."
                cell.uploadLbl.imageWithText(imageName1: "profile_verify_upload", imageName2: "", text:" Upload Selfie")
                 /*if self.imagearray.count != 0 {*/
                let imageCount = self.imagearray.count
                 if imageCount >= 2 { // Munish
                     if self.imagearray[1] != "" {
                         cell.pdfView.isHidden = false
                         cell.nameLbl.text = self.imagearray[indexPath.row - 1]
                     }else {
                         cell.pdfView.isHidden = true
                     }
                }else {
                    cell.pdfView.isHidden = true
                }
                cell.uploadBtn.tag = indexPath.row
                cell.uploadBtn.addTarget(self, action: #selector(uploadButtonAct), for: .touchUpInside)
                cell.headerLbl1.isUserInteractionEnabled = true
                cell.headerLbl1.imageWithText(imageName1: "profile_varify2", imageName2: "option_image", text:" Take a selfie with your valid ID (Optional) ")
                cell.headerLbl2.text = "Take a clear photo of you holding your choosen valid ID"
            }else {
                cell.visibleLbl.text = "We may ask for a proof of residency if the address indicated in your valid ID is different from your profile's residential address."
                cell.headerLbl1.isUserInteractionEnabled = true
                cell.uploadLbl.imageWithText(imageName1: "profile_verify_upload", imageName2: "", text:" Upload proof of Residency")
                 /*if self.imagearray.count != 0 {*/
                 if self.imagearray.count == 3 {
                     if self.imagearray[2] != "" { // Munish
                         cell.pdfView.isHidden = false
                         cell.nameLbl.text = self.imagearray[indexPath.row - 1]
                     }else {
                         cell.pdfView.isHidden = true
                     }
                   
                }else {
                    cell.pdfView.isHidden = true
                }
                cell.uploadBtn.tag = indexPath.row
                cell.uploadBtn.addTarget(self, action: #selector(uploadButtonAct), for: .touchUpInside)
                cell.headerLbl1.imageWithText(imageName1: "profile_verify3", imageName2: "option_image", text:  " Upload proof of residency (Optional) ")
                print("cell.headerLbl1:\(cell.headerLbl1.text)")
                cell.headerLbl2.text = "Electricity Bill, Internet Bill, Water Bill, Lease Contrast, etc."
                cell.separatorView.isHidden = true
            }
            return cell
        }
        
    }
    
    @objc func tapLabel(gesture: UITapGestureRecognizer) {
        
        var sec = 0
        var row = 0
        if let labelView = gesture.view as? UILabel {
            sec = labelView.tag / 10
            row = labelView.tag % 10
        }
    
        if let cell = tableView.cellForRow(at: IndexPath(row: row, section: sec)) as? VerifyCell {
            if cell.visibleView.isHidden {
                cell.visibleView.isHidden = false
            }else {
                cell.visibleView.isHidden = true
            }
        }
    }
    @objc func tapfullimage(gesture: UITapGestureRecognizer) {
        var sec = 0
        var row = 0
        if let labelView = gesture.view {
            sec = labelView.tag / 10
            row = labelView.tag % 10
        }
        
        if row == 1 && self.imagearray[0].contains(".jpeg") || row == 2 && self.imagearray[1].contains(".jpeg") || row == 3 && self.imagearray[2].contains(".jpeg"){
            print("image file")
            self.showimage(value: row, value1: sec)
        }else {
            let pageobj = StripeViewController()
            
            pageobj.stripe_url = "https://appservices.hitasoft.in/ampersand/albums/images/users/\(self.imagearray[row - 1])"
            self.navigationController?.pushViewController(pageobj, animated: true)
            print("pdf file")
        }
        
    }
    
    func showimage(value: Int,value1: Int){
        
        if let cell = tableView.cellForRow(at: IndexPath(row: value, section: value1)) as? VerifyCell, let imageView = cell.imageView{
            
            
            
            let fullScreenController = FullScreenSlideshowViewController()
            
            fullScreenController.backgroundColor = UIColor.white
            fullScreenController.closeButton.setImage(#imageLiteral(resourceName: "cancel"), for: .normal)
            fullScreenController.closeButton.imageEdgeInsets = UIEdgeInsets(top: 10, left: 10, bottom: 10, right: 10)
            fullScreenController.closeButton.tintColor = .black
            var imageSource = [SDWebImageSource]()
            if value == 1 {
                imageSource.append(SDWebImageSource(urlString: "https://appservices.hitasoft.in/ampersand/albums/images/users/\(self.imagearray[value - 1])", placeholder: #imageLiteral(resourceName: "placeholder"))!)
                
            }else if value == 2 {
                imageSource.append(SDWebImageSource(urlString: "https://appservices.hitasoft.in/ampersand/albums/images/users/\(self.imagearray[value - 1])", placeholder: #imageLiteral(resourceName: "placeholder"))!)
            }else {
                imageSource.append(SDWebImageSource(urlString: "https://appservices.hitasoft.in/ampersand/albums/images/users/\(self.imagearray[value - 1])", placeholder: #imageLiteral(resourceName: "placeholder"))!)
            }
            
            slideshowTransitioningDelegate = ZoomAnimatedTransitioningDelegate(imageView: imageView, slideshowController: fullScreenController)
            fullScreenController.transitioningDelegate = slideshowTransitioningDelegate
            
            fullScreenController.inputs = imageSource
            present(fullScreenController, animated: true, completion: nil)
        }
    }
    
    @objc func tapimage(gesture: UITapGestureRecognizer) {
        var sec = 0
        var row = 0
        if let labelView = gesture.view as? UIImageView {
            sec = labelView.tag / 10
            row = labelView.tag % 10
        }
        print("row:\(row)")
        if let cell = tableView.cellForRow(at: IndexPath(row: row, section: sec)) as? VerifyCell {
            if row == 1 {
               self.imagearray[0] = ""
            
            }else if row == 2 {
                self.imagearray[1] = ""
            }else {
                self.imagearray[2] = ""
            }
            cell.pdfView.isHidden = true
            self.tableView.reloadData()
            
        }
    }
    
    @objc func uploadButtonAct(_ sender: UIButton) {
        self.id = sender.tag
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
        
        let document = UIAlertAction(title:"document", style: .default) { action -> Void in
           self.picdocument()
        }
        
       
        
        let cancel = UIAlertAction(title:(Utility().language().value(forKey: "cancel") as? String ?? ""), style: .cancel)
        alertController.addAction(camera)
        alertController.addAction(gallery)
        alertController.addAction(document)
        alertController.addAction(cancel)
        self.present(alertController, animated: true, completion: nil)
    }
    
    func picdocument(){
        let types: NSArray = NSArray.init(objects: kUTTypePDF)
        let documentPicker = UIDocumentPickerViewController(documentTypes: types as! [String], in: .import)
        documentPicker.view.semanticContentAttribute = .forceLeftToRight
        for subview in documentPicker.view.subviews {
            subview.semanticContentAttribute = .forceLeftToRight
        }
        documentPicker.delegate = self
        self.present(documentPicker, animated: true)
    }
  
    //MARK: Document picker delegate
       func documentPicker(_ controller: UIDocumentPickerViewController, didPickDocumentsAt urls: [URL]) {
           if urls.count > 0 {
               do {
                  let fileData = try Data(contentsOf: urls[0])
                   let fileName = urls[0].lastPathComponent
                   let extensionType = ".\(urls[0].pathExtension)"
                   self.createSpinnerView(self.child)
                   UploadServices().uploadProfilePic(profileimage: fileData, user_id: UserDefaultModule().getCurrentUserID()! as String, type: "profile", imagecount: "", documentType: "document") { (response) in
                       print(response)
                       if (response["status"] as? String ?? "") == "false" {
                           self.removeSpinnerView(self.child)
                           let alert = UIAlertController(title: nil, message: response["message"] as? String ?? "", preferredStyle: .alert)
                           alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
                           self.present(alert, animated: true, completion: nil)
                       }
                       else {
                           self.removeSpinnerView(self.child)
                           let res = response["result"] as! Dictionary<String, String>
                           let imageName = (res["name"] ?? "")
                           if self.id == 1 {
                               self.imagearray[0] = imageName
                           }else if self.id == 2 {
                               self.imagearray[1] = imageName
                           }else {
                               self.imagearray[2] = imageName
                           }
                           
                           self.tableView.reloadData()
                           
                       }
                   }
                   
               } catch {
                   print("Unable to load data: \(error.localizedDescription)")
               }
           }
       }
  
    func documentPickerWasCancelled(_ controller: UIDocumentPickerViewController) {
        print("view was cancelled")
        controller.dismiss(animated: true, completion: nil)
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
    
    func moveToCamera() {
        DispatchQueue.main.async {
            self.imagePicker.allowsEditing = false
            self.imagePicker.sourceType = .camera
            self.imagePicker.modalPresentationStyle = .fullScreen
            self.navigationController?.present(self.imagePicker, animated: true, completion: nil)
        }
    }
    
    
    
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    
    
}

extension VerifyProfilePage:UIImagePickerControllerDelegate,UINavigationControllerDelegate, UIDocumentPickerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let pickedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            let imageView = UIImageView()
            imageView.image = pickedImage
            let imageData = pickedImage.jpegData(compressionQuality: 0)! as Data
            self.createSpinnerView(self.child)
            UploadServices().uploadProfilePic(profileimage: imageData , user_id: UserDefaultModule().getCurrentUserID()! as String, type: "profile", imagecount: "", documentType: "") { (response) in
                print(response)
                if (response["status"] as? String ?? "") == "false" {
                    self.removeSpinnerView(self.child)
                    let alert = UIAlertController(title: nil, message: response["message"] as? String ?? "", preferredStyle: .alert)
                    alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
                    self.present(alert, animated: true, completion: nil)
                }
                else {
                    self.removeSpinnerView(self.child)
                    let res = response["result"] as! Dictionary<String, String>
                    let imageName = (res["name"] ?? "")
                    if self.imagearray.count != 0 {
                        if self.id == 1 {
                            self.imagearray[0] = imageName
                        }else if self.id == 2 {
                            self.imagearray[1] = imageName
                        }else {
                            self.imagearray[2] = imageName
                        }
                    }
                   
                    self.tableView.reloadData()
                    
                }
            }

            self.navigationController?.dismiss(animated: true, completion: nil)
        }
    }
    
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        self.navigationController?.dismiss(animated: true, completion: nil)
    }
}

extension UILabel {
    func imageWithText(imageName1:String, imageName2:String, text:String){
        let imageAttachment = NSTextAttachment()
        imageAttachment.image = UIImage(named:imageName1)
        let imageOffsetY: CGFloat = -5.0
        imageAttachment.bounds = CGRect(x: 0, y: imageOffsetY, width: imageAttachment.image!.size.width, height: imageAttachment.image!.size.height)
        let attachmentString = NSAttributedString(attachment: imageAttachment)
        print("attachmentString:\(attachmentString)")
        let completeText = NSMutableAttributedString(string: "")
        let myString = text
        let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: myString)
    
        attributedString.setColorForText(textForAttribute: "(Optional)", withColor: UIColor(named: "gray_color")!)
//        let textAfterIcon = NSAttributedString(string: attributedString)
        completeText.append(attachmentString)
        completeText.append(attributedString)
        if imageName2 != "" {
            let imageAttachment1 = NSTextAttachment()
            imageAttachment1.image = UIImage(named:imageName2)
            
            let imageOffsetY1: CGFloat = -5.0
            imageAttachment1.bounds = CGRect(x: 0, y: imageOffsetY1, width: imageAttachment1.image!.size.width, height: imageAttachment1.image!.size.height)
  
            let attachmentString1 = NSAttributedString(attachment: imageAttachment1)
            completeText.append(attachmentString1)
        }
        self.attributedText = completeText
    }
}
