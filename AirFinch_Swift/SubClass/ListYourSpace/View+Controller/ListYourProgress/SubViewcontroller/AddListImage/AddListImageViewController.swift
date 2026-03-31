
import UIKit
import AVFoundation
import Alamofire

protocol ListImageDelegate {
    func updateResult(_ result: viewResult?)
}
class AddListImageViewController: UIViewController {
    
    //MARK:-Outlets
    @IBOutlet weak var bottomConst: NSLayoutConstraint!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var videoTextField: UITextField!
    @IBOutlet weak var videoTitleLabel: UILabel!
    @IBOutlet weak var videoStackView: UIStackView!
    @IBOutlet weak var photosButton: UIButton!
    
    //MARK:-Variables
    let imagePicker = UIImagePickerController()
    var photosArr = [String]()
    var photosURLArr = [String]()
    var imageArr = [UIImage]()
    var viewModel = ListViewModel()
    var result: viewResult?
    var listVC:ListProgressPage?
    var completeListVC:CompleteListViewController?
    var viewTag = 0
    var delegate: ListImageDelegate?
    var listid = ""
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool)
    {
        configUI()
        self.collectionView.reloadData()
    }
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    func configUI() {
        self.videoTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "video_url")
        self.videoTextField.config(color: UIColor(named: "primary_text") ?? .white, align: .left, placeHolder: "optional", Font: regularFont)
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: false, vc: self, transparantView: false)

        self.navigationController?.customRightBarButtonView(title: "", fColor: "TitleColor", fontName: fontRegular16, imageName: "plus", isLeft: false, vc: self, transparantView: false)
        self.photosButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "add_photos")
        self.photosButton.backgroundColor = UIColor(named: "accent") ?? .white
        self.photosButton.cornerMiniumRadius()
        self.navigationController?.customNavigationBarView(title: (Utility().language().value(forKey: "photos") as? String ?? ""), fColor: "TitleColor", fontName: regular22, vc: self)
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.collectionView.register(UINib(nibName: "PhotosCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "PhotosCollectionViewCell")
        self.imagePicker.delegate = self
        NotificationCenter.default.addObserver(self, selector: #selector(keyboardWillShow), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(notification:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        self.videoTextField.text = self.result?.videoUrl ?? ""
        self.listid = self.result?.listId ?? ""
        print("ListID==> \(self.listid)")
    }
    @objc func keyboardWillHide(notification: NSNotification) {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            self.bottomConst.constant = 15
            UIView.animate(withDuration: 0.5, animations: { () -> Void in
                self.view.layoutIfNeeded()
            })
            //print(keyboardHeight)
        }
    }
    
    @objc func keyboardWillShow(notification: NSNotification)
    {
        if let keyboardSize = (notification.userInfo?[UIResponder.keyboardFrameEndUserInfoKey] as? NSValue)?.cgRectValue {
            let keyboardHeight = keyboardSize.height
            self.bottomConst.constant = keyboardHeight + 15
            UIView.animate(withDuration: 0.5, animations: { () -> Void in
                self.view.layoutIfNeeded()
            })
//            self.view.frame = tableFrame
            //print(keyboardHeight)
        }
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 0 {
                self.navigationController?.popViewController(animated: true)
            }
            else {
                if self.photosURLArr.count < 5 {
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
                else {
                    self.view.makeToast(Utility().language().value(forKey: "addimage") as? String ?? "")
                }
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
    @IBAction func addPhotoButtonAct(_ sender: UIButton) {
        
        if self.photosURLArr.count > 0 {
            if URL(string: self.videoTextField.text!) == nil && self.videoTextField.text != "" {
                self.view.makeToast(Utility().language().value(forKey: "enter_valid_url") as? String ?? "")
            }
            else {
                CreateListModel.shared.video_url = self.videoTextField.text!
            }
            for photo in self.photosURLArr {
                if let url = URL(string: photo) {
                    let fileName = url.lastPathComponent
                    self.photosArr.append(fileName)
                }
            }
            let data = try! JSONSerialization.data(withJSONObject: self.photosArr, options:.prettyPrinted)
            let jsonStr  = String(data: data, encoding: String.Encoding(rawValue: String.Encoding.utf8.rawValue))
            print(jsonStr ?? "")
            CreateListModel.shared.photo = jsonStr ?? ""
            var param: Parameters = ["user_id": UserDefaultModule().getCurrentUserID()! as String, "list_id":self.listid, "photo": (jsonStr ?? ""), "video_url":self.videoTextField.text!] as [String : Any]
            param["weekend_fee"] = self.result?.weekendFee ?? ""
            param["cleaning_fee"] = self.result?.cleaningFee ?? ""
            param["service_fee"] = self.result?.serviceFee ?? ""
            
            //Minimum Rental Price
            param["minimum_rental"] = self.result?.minimum_rental ?? ""

            self.viewModel.createListData(param: param, onSuccess: { (success) in
                print(success)
            self.delegate?.updateResult(self.viewModel.viewModel?.result)
            self.navigationController?.popViewController(animated: true)
            }) { (failure) in
                print(failure)
            }
        }
        else {
            self.view.makeToast(Utility().language().value(forKey: "notoadd") as? String ?? "")
        }
    }
    func moveToCamera()   {
        DispatchQueue.main.async {
            self.imagePicker.allowsEditing = false
            self.imagePicker.sourceType = .camera
            self.imagePicker.modalPresentationStyle = .fullScreen
            self.navigationController?.present(self.imagePicker, animated: true, completion: nil)
        }
    }

}

extension AddListImageViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.photosURLArr.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "PhotosCollectionViewCell", for: indexPath) as! PhotosCollectionViewCell
            cell.loadFromURL(self.photosURLArr[indexPath.row])
        cell.cancelButton.tag = indexPath.row
        cell.cancelButton.addTarget(self, action: #selector(cancelButtonAct(_:)), for: .touchUpInside)
        return cell
    }
    @objc func cancelButtonAct(_ sender: UIButton) {
        let alertController = UIAlertController(title: nil, message: Utility().language().value(forKey: "remove_image") as? String ?? "", preferredStyle: .alert)
        let okButton = UIAlertAction(title: "DELETE", style: .default)
        {
            (action) in
            if self.photosURLArr.count > sender.tag {
                self.photosURLArr.remove(at: sender.tag)
                //self.photosArr.removeAll()
                self.collectionView.reloadData()
                
            }
            self.photosArr = self.photosURLArr.compactMap{ URL(string: $0)?.lastPathComponent }
            let data = try! JSONSerialization.data(withJSONObject: self.photosArr, options:.prettyPrinted)
            let jsonStr  = String(data: data, encoding: String.Encoding(rawValue: String.Encoding.utf8.rawValue))
            print("jsonstr\(jsonStr ?? "")")
            CreateListModel.shared.photo = jsonStr ?? ""
            var param: Parameters = ["user_id": UserDefaultModule().getCurrentUserID()! as String, "list_id":self.result?.listId ?? "", "photo": (jsonStr ?? ""), "video_url":self.videoTextField.text!] as [String : Any]
            
            param["weekend_fee"] = self.result?.weekendFee ?? ""
            param["cleaning_fee"] = self.result?.cleaningFee ?? ""
            param["service_fee"] = self.result?.serviceFee ?? ""
            
            //Minimum Rental Price
            param["minimum_rental"] = self.result?.minimum_rental ?? ""

            self.viewModel.createListData(param: param, onSuccess: { (success) in
                print("successData\(success)")
            self.delegate?.updateResult(self.viewModel.viewModel?.result)
//            self.navigationController?.popViewController(animated: true)
                
                // secondary Option
//                let pageObj = ListProgressPage()
//                pageObj.result = self.viewModel.viewModel?.result
//                self.navigationController?.pushViewController(pageObj, animated: true)
                
            }) { (failure) in
                print(failure)
            }
        }
        let cancel = UIAlertAction(title:"Cancel", style: .cancel)
        alertController.addAction(okButton)
        alertController.addAction(cancel)
        self.present(alertController, animated: true, completion: nil)
    }
    
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        if indexPath.row == 0 {
            return CGSize(width: self.collectionView.frame.width, height: 200)
        }
        else {
            return CGSize(width: (self.collectionView.frame.width / 2 - 5), height: 100)
        }
    }
}
extension AddListImageViewController:UIImagePickerControllerDelegate,UINavigationControllerDelegate {
    func imagePickerController(_ picker: UIImagePickerController, didFinishPickingMediaWithInfo info: [UIImagePickerController.InfoKey : Any]) {
        if let pickedImage = info[UIImagePickerController.InfoKey.originalImage] as? UIImage {
            let imageView = UIImageView()
            imageView.image = pickedImage
            self.uploadImage(pickedImage)
            self.navigationController?.dismiss(animated: true, completion: nil)
        }
    }
    func uploadImage(_ image: UIImage) {
        if let img = image.fixedOrientation() {
            let imageData = img.jpegData(compressionQuality: 0.5)! as Data
            Utility().startAnimation(viewController: self)
            UploadServices().uploadListPic(profileData: [imageData] , user_id: UserDefaultModule().getCurrentUserID()! as String, type: "listing", imagecount: "1") { (response) in
                print("Response \(response)")
                if (response["status"] as? String ?? "") == "false" {
                    
                    let alert = UIAlertController(title: nil, message: (Utility().language().value(forKey: "Please_upload_valid") as? String ?? "Please_upload_valid"), preferredStyle: .alert)
                    let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                        
                    }
                    alert.addAction(action)
                    self.present(alert, animated: true, completion: nil)
                    Utility().stopAnimation(viewController: self)
                }
                else {
                    let res = response["result"] as! Dictionary<String, String>
                    let imageName = (res["name"] ?? "")
                    self.photosURLArr.append(res["image"] ?? "")
                    self.collectionView.reloadData()
                    Utility().stopAnimation(viewController: self)
                }
            }
        }
    }
    func imagePickerControllerDidCancel(_ picker: UIImagePickerController) {
        self.navigationController?.dismiss(animated: true, completion: nil)
    }
}
extension AddListImageViewController: UITextFieldDelegate {
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        return true
    }
}
extension UIImage {
    
    func fixedOrientation() -> UIImage? {
        
        guard imageOrientation != UIImage.Orientation.up else {
            //This is default orientation, don't need to do anything
            return self.copy() as? UIImage
        }
        
        guard let cgImage = self.cgImage else {
            //CGImage is not available
            return nil
        }
        
        guard let colorSpace = cgImage.colorSpace, let ctx = CGContext(data: nil, width: Int(size.width), height: Int(size.height), bitsPerComponent: cgImage.bitsPerComponent, bytesPerRow: 0, space: colorSpace, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else {
            return nil //Not able to create CGContext
        }
        
        var transform: CGAffineTransform = CGAffineTransform.identity
        
        switch imageOrientation {
        case .down, .downMirrored:
            transform = transform.translatedBy(x: size.width, y: size.height)
            transform = transform.rotated(by: CGFloat.pi)
            break
        case .left, .leftMirrored:
            transform = transform.translatedBy(x: size.width, y: 0)
            transform = transform.rotated(by: CGFloat.pi / 2.0)
            break
        case .right, .rightMirrored:
            transform = transform.translatedBy(x: 0, y: size.height)
            transform = transform.rotated(by: CGFloat.pi / -2.0)
            break
        case .up, .upMirrored:
            break
        }
        
        //Flip image one more time if needed to, this is to prevent flipped image
        switch imageOrientation {
        case .upMirrored, .downMirrored:
            transform = transform.translatedBy(x: size.width, y: 0)
            transform = transform.scaledBy(x: -1, y: 1)
            break
        case .leftMirrored, .rightMirrored:
            transform = transform.translatedBy(x: size.height, y: 0)
            transform = transform.scaledBy(x: -1, y: 1)
        case .up, .down, .left, .right:
            break
        }
        
        ctx.concatenate(transform)
        
        switch imageOrientation {
        case .left, .leftMirrored, .right, .rightMirrored:
            ctx.draw(self.cgImage!, in: CGRect(x: 0, y: 0, width: size.height, height: size.width))
        default:
            ctx.draw(self.cgImage!, in: CGRect(x: 0, y: 0, width: size.width, height: size.height))
            break
        }
        
        guard let newCGImage = ctx.makeImage() else { return nil }
        return UIImage.init(cgImage: newCGImage, scale: 1, orientation: .up)
    }
}
