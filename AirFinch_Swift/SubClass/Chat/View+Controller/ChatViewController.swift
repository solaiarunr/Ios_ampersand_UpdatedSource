
import UIKit
import SwiftyJSON
import NVActivityIndicatorView
//import GiphyUISDK
//import GiphyCoreSDK
//import iRecordView
import AVFAudio
import Alamofire
import FirebaseAuthUI
import FirebasePhoneAuthUI
//import MLKitSmartReply

class ChatViewController: UIViewController {
    
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var stackViewBottomConst: NSLayoutConstraint!
    @IBOutlet weak var activityView: NVActivityIndicatorView!
    @IBOutlet weak var chatStackView: UIStackView!
    @IBOutlet weak var textViewHeightConst: NSLayoutConstraint!
    @IBOutlet weak var sendButton: UIButton!
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var tableView: UITableView!
    
    @IBOutlet weak var deleteView: UIView!
    @IBOutlet weak var deleteLbl: UILabel!
    
    var account_status = ""
    /*
    // voice addon
    @IBOutlet weak var recordView: RecordView!
    @IBOutlet weak var recordButton: RecordButton!
    let recorderView = RecordView()
     */
    let IS_AUDIO = false
    
    /*
    // Smart Reply
    var smartReplyArray = [SmartReplySuggestion]()
     */
    var isFromPushNotification = false
    

    var recordingSession: AVAudioSession!
    var audioRecorder: AVAudioRecorder!
    var audioduration = ""
    var selectedAudio = ""
    var upload_audio = ""
    var chatType = ""
    var user_type = ""
    
    var audioPlayer = AVAudioPlayer()
    var timer = Timer()
    var counter = 0
    var isCancel = false
    // let child = SpinnerViewController()
    
    
    // gif addon
    @IBOutlet weak var gifbtn: UIButton!
    let IS_GIF = false
    
    var viewModel = ChatViewModel()
    var id = ""
    var userName = ""
    var offset = 0
    var limit = 20
    var isFound = true
    var tempData = [ChatResultModel]()
    var chatData = [ChatResultModel]()
    var refreshControl = UIRefreshControl()
    var status = ""
    var claim_status = ""
    
    var listID = ""
    var receiverID = ""
    var receiverImage = ""
    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    
    var inbox_result: InboxResultModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.TableViewLoadAnimation(0)
        self.view.addSubview(indicatorView)
        
        /*
         //Smartreply
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
         */
        
//        SocketClass.sharedInstance.connectChat(messageID: self.id)
//        SocketClass.sharedInstance.delegate = self
        self.configUI()
        // Do any additional setup after loading the view.
    }
    
    
    override func viewDidLayoutSubviews() {
        
        self.deleteView.specificCornerRadius1(radius: 20)
    }
    
    
    override func viewWillAppear(_ animated: Bool) {
        
        if self.account_status == "deleted"{
            self.deleteView.isHidden = false
        }else{
            self.deleteView.isHidden = true
        }
        
        SocketClass.sharedInstance.connect1()
        SocketClass.sharedInstance.connectChat(messageID: self.id)
        SocketClass.sharedInstance.delegate = self
        self.navigationController?.isNavigationBarHidden = false
        DispatchQueue.main.async {
            NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        }
        self.tableView.reloadData()
//        self.configUI()
    }
    
    
    @objc func refresh(_ sender:UIRefreshControl) {
        self.offset = self.chatData.count
        if self.offset == 0 {
            self.tempData.removeAll()
        }
        self.loadData()
    }
    
    //Chat translate
    /*
    @objc func rightBarButtonTabbed(_ sender: UIButton) {
        
        if let recorder = audioRecorder, recorder.isRecording {
            return
        }
        else {
            // MARK: Translation
            let pageObj = TranslateViewController()
            pageObj.refreshPage = { (_ refresh: Bool) in
                if refresh {
                    self.tableView.reloadData()
                }
            }
            self.navigationController?.pushViewController(pageObj, animated: true)
            
        }
    }
    
    func setRightBarButtonItem() {
        let rbutton: UIButton = UIButton(type: UIButton.ButtonType.custom)
        rbutton.setImage(#imageLiteral(resourceName: "chat_translate-3").imageFlippedForRightToLeftLayoutDirection(), for: UIControl.State.normal)
        rbutton.tintColor = UIColor(named: "AppColor")
        rbutton.frame = CGRect(x: 0, y: 0, width: 20, height: 20)
        rbutton.imageEdgeInsets = UIEdgeInsets(top: 3, left: 3, bottom: 3, right: 3)
//        rbutton.contentEdgeInsets = UIEdgeInsets(top: 0, left: 6, bottom: 0, right: -6)
        rbutton.tag = 1
        rbutton.addTarget(self, action: #selector(self.rightBarButtonTabbed), for: .touchUpInside)
        self.navigationItem.rightBarButtonItem = UIBarButtonItem(customView: rbutton)
    }
     */

    func configUI() {
        
        self.deleteView.isHidden = true
        self.deleteView.backgroundColor =  UIColor.init(named: "secondary_text")
        self.deleteView.specificCornerRadius1(radius: 20)
        self.deleteLbl.config(color: UIColor.white, font: regularFont, align: .center, text: "deleted_account_chat")
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(sender:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(sender:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        self.textView.textContainerInset = UIEdgeInsets(top: 10, left: 0, bottom: 10, right: 10)
        
        self.navigationController?.isNavigationBarHidden = false
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: userName, fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        
        self.tableView.register(UINib(nibName: "ChatTableViewCell", bundle: nil), forCellReuseIdentifier: "ChatTableViewCell")
        
        
        self.tableView.register(UINib(nibName: "EmojiTableViewCell", bundle: nil), forCellReuseIdentifier: "EmojiTableViewCell")
        self.tableView.register(UINib(nibName: "ProfileTabelCell", bundle: nil), forCellReuseIdentifier: "ProfileTabelCell")
        self.tableView.register(UINib(nibName: "VoiceTableViewCell", bundle: nil), forCellReuseIdentifier: "VoiceTableViewCell")
         
        
        refreshControl.attributedTitle = NSAttributedString(string: "Pull to refresh")
        refreshControl.addTarget(self, action: #selector(refresh(_:)), for: UIControl.Event.valueChanged)
        tableView.addSubview(refreshControl)
        Utility().startAnimation(viewController: self)
        self.chatData.removeAll()
        self.tempData.removeAll()
        self.offset = 0
        self.isFound = true
        self.chatStackView.isHidden = true
        self.loadData()
        // gif addon
        self.gifbtn.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, title: "")
        gifbtn.setImage(UIImage(named: "Gif"), for: .normal)
        gifbtn.imageEdgeInsets = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
        
        // TextView & Send Button
        self.textViewHeightConst.priority = .defaultHigh
        self.textView.config(color: UIColor(named: "secondary_text") ?? .white, font: regularFont, align: .left, text: "write_a_message")
        self.textView.layer.cornerRadius = 20
        self.sendButton.config(color: UIColor(named: "accent") ?? .white, font: regularFont, align: .right, title: "send")
        self.gifbtn.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .right, title: "")
        //self.recordButton.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .right, title: "")
        
        self.tableView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tableViewact)))
        
        // Gif Addon
        print("IS_GIF:\(IS_GIF)")
        self.gifbtn.isHidden = !IS_GIF
        
        //Smart reply
        self.collectionView.isHidden = true
        
        
        /*
        // Smart Reply
        self.collectionView.register(UINib(nibName: "SmartReplyCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "SmartReplyCollectionViewCell")
        if let flowLayout = self.collectionView.collectionViewLayout as? UICollectionViewFlowLayout {
            flowLayout.estimatedItemSize = CGSize(width: 1, height: 1)
        }
         */
         
         
        // audio add on
        //self.configRecordView()
        //self.recordButton.isHidden = false
        self.sendButton.isHidden = true
        
        /*
         //Chat translate
        self.setRightBarButtonItem()
         */
    }
    @objc func tableViewact() {
        
        // Do your thang here!
        
//        self.view.endEditing(true)
//        for textField in self.view.subviews where textField is UITextField {
//            textField.resignFirstResponder()
//        }
        
    }
    override func viewWillDisappear(_ animated: Bool) {
        // Audio addon
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
        
       // self.stopAudio()
        
    }
    @objc func keyboardWillShow(sender: NSNotification) {
        let info = sender.userInfo!
        let keyboardFrame: CGRect = (info[UIResponder.keyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        self.stackViewBottomConst.constant = keyboardFrame.height
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
        print(self.stackViewBottomConst.constant)
        self.viewDidLayoutSubviews()
    }
    @objc func keyboardWillHide(sender: NSNotification) {
        self.stackViewBottomConst.constant = 0
        print(self.stackViewBottomConst.constant)
        DispatchQueue.main.async {
            
            self.tableView.reloadData()
            if (self.chatData.count - 1) > 0 {
                self.tableView.scrollToRow(at: IndexPath(row: (self.chatData.count - 1), section: 0), at: .bottom, animated: false)
            }
        }
        //        self.bgView.frame.size.height = self.view.frame.size.height + keyboardFrame.height
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let recorder = audioRecorder, recorder.isRecording {
            return
        }
        else if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            
            if isLeft == 0 {
                
                if isFromPushNotification {
                    if self.user_type == "host"{
                        self.appDelegate.hostTabbarSettings(0)
                    }else{
                        self.appDelegate.settingRootViewControllerFunction(3)
                    }
            
//                    let userID = "\((UserDefaultModule().getCurrentUserID()!))"
//                     if userID != self.receiverID {
//                         self.appDelegate.settingRootViewControllerFunction(3)
//                     }else{
//                         self.appDelegate.hostTabbarSettings(0)
//                     }
                
//                   let userID = "\((UserDefaultModule().getCurrentUserID()!))"
//                    if userID != "\(self.viewModel.chatModel?.userId ?? 0)" {
//
//                        self.appDelegate.settingRootViewControllerFunction(3)
//
//                    }else{
//                        self.appDelegate.hostTabbarSettings(0)
//                    }
  
                }else{
                    self.navigationController?.popViewController(animated: true)
                }
                
                
            }

    
//            if isLeft == 0 {
//                if let viewController = self.navigationController?.previousViewController {
//                    self.navigationController?.popViewController(animated: true)
//                }
//                else {
//                    let userID = "\((UserDefaultModule().getCurrentUserID()!))"
//                    if userID != "\(self.viewModel.chatModel?.userId ?? 0)" {
//                        self.appDelegate.settingRootViewControllerFunction(3)
//                    }
//                    else {
//                        self.appDelegate.hostTabbarSettings(0)
//                    }
//                }
//            }
            
        }
    }
    func TableViewLoadAnimation(_ tag: Int) {
        self.scrollToBottom()
        if tag == 0 {
            self.activityView.isHidden = true
            self.activityView.stopAnimating()
        }
        else {
            self.activityView.isHidden = false
            self.activityView.startAnimating()
        }
    }
    
    func loadData() {
        self.viewModel.getChatData(user_id: "\((UserDefaultModule().getCurrentUserID()!))", offset: "\(offset)", limit: "\(limit)", id: id, onSuccess: { (success) in
            if !(self.viewModel.chatModel?.status ?? false) {
                self.isFound = false
            }
            else {
                self.status = self.viewModel.chatModel?.orderStatus ?? ""
                self.claim_status = self.viewModel.chatModel?.admin_claim_status ?? ""
                self.receiverID = "\(self.viewModel.chatModel?.userId ?? 0)"
                self.listID = "\(self.viewModel.chatModel?.listId ?? 0)"
                self.account_status = self.viewModel.chatModel?.account_status ?? ""
                

                if self.account_status == "deleted"{
                    self.deleteView.isHidden = false
                }else{
                    self.deleteView.isHidden = true
                }
                
                if self.viewModel.chatModel?.result != nil {
                    var arr = [ChatResultModel]()
                    if self.tempData.count > 0
                    {
                        for temp in self.tempData {
                            if !(self.viewModel.chatModel?.result.contains(where: {$0.chatId == temp.chatId}) ?? true) {
                                arr.append(temp)
                            }
                        }
                        self.tempData += arr
                    }
                    else {
                        self.tempData = self.viewModel.chatModel!.result
                    }
                    
                }
                self.chatData = self.tempData.reversed()
                self.chatStackView.isHidden = false
                self.tableView.reloadData()
                self.scrollToBottom()
                /*
                self.loadSmartReply()
                 */
            }
            Utility().stopAnimation(viewController: self)
            self.refreshControl.endRefreshing()
        }) { (failure) in
            Utility().stopAnimation(viewController: self)
        }
    }
    
    @IBAction func gifButtonAct(_ sender: UIButton) {
        
        /*
        // gif addon
        self.textView.resignFirstResponder()
        Giphy.configure(apiKey: "wUJ7RuHbc0yBZ3etnoqI5ZucdCNZkCjv")
        let giphy = GiphyViewController()
        GiphyViewController.trayHeightMultiplier = 0.7
        giphy.shouldLocalizeSearch = true
        giphy.delegate = self
        giphy.dimBackground = true
        giphy.theme = GPHTheme(type: .light)
        giphy.mediaTypeConfig = [.emoji,.gifs,.stickers,.text]
        giphy.modalPresentationStyle = .overCurrentContext
        present(giphy, animated: true, completion: nil)
         */
        
    }
    /*
    func loadSmartReply() {
        self.collectionView.isHidden = true
        
        
        smartReplyArray.removeAll()
        let userID = "\((UserDefaultModule().getCurrentUserID()!))"
        if userID != "\(chatData.last?.userId ?? 0)" {
            let message = TextMessage(text: "\(chatData.last?.message ?? "")", timestamp: Date().timeIntervalSince1970, userID: "userId", isLocalUser: false)
            SmartReply.smartReply().suggestReplies(for: [message]) { result, error in
                guard error == nil, let result = result else {
                    return
                }
                if (result.status == .notSupportedLanguage) {
                    print("Not supported Language")
                    // The conversation's language isn't supported, so
                    // the result doesn't contain any suggestions.
                }
                else if (result.status == .success) {
                    print("Success")
                    self.smartReplyArray = result.suggestions
                    if self.smartReplyArray.count > 0 {
                        self.collectionView.isHidden = false
                        DispatchQueue.main.async {
                            self.collectionView.reloadData()
                            if (self.chatData.count - 1) > 0 {
                                self.tableView.scrollToRow(at: IndexPath(row: (self.chatData.count - 1), section: 0), at: .bottom, animated: false)
                            }
                        }
                    }
                    // Successfully suggested smart replies.
                    // ...
                }
            }
            
        }
        else {
            smartReplyArray.removeAll()
            self.collectionView.reloadData()
        }
         
  
    }
     */
    @IBAction func sendButtonAct(_ sender: UIButton) {
    
        let message = self.textView.text.trimmingCharacters(in: .whitespaces)
        if self.textView.tag != 0 && message != "" {
            let requestDict = NSMutableDictionary()
            requestDict.setValue(self.listID, forKey: "listingId")
            requestDict.setValue(self.receiverID, forKey: "receiverId")
            requestDict.setValue(self.id, forKey: "inquiryId")
            requestDict.setValue((UserDefaultModule().getCurrentUserID() as String? ?? ""), forKey: "senderId")
            requestDict.setValue(self.textView.text!.html2String, forKey: "message")
            requestDict.setValue("text", forKey: "chat_type")
            //            requestDict.setValue("", forKey: "audio_duration")
            
            print("socket_status_messagepage1:\(SocketClass.sharedInstance.isConnected)")
            SocketClass.sharedInstance.sendMsg(requestDict: requestDict)
            print("socket_status_messagepage2:\(SocketClass.sharedInstance.isConnected)")
            self.viewModel.sendChatData(user_id: "\((UserDefaultModule().getCurrentUserID()!))", message: (self.textView.text!.html2String), receiverId: self.receiverID, listingId: self.listID,id: self.id, chat_type: "text", audio_duration: "", onSuccess: { (success) in
                print(success)
            }) { (failure) in
                print(failure)
            }
            // Send chat Act
            var data: [String: Any] = [:]
            data["chat_id"] = self.id
            let timezoneOffset =  TimeZone.current.secondsFromGMT()
            let epochDate = (Date().timeIntervalSince1970)
            let localDate = (epochDate + Double(timezoneOffset))
            data["date"] = localDate
            data["time"] = epochDate
            data["user_id"] = (UserDefaultModule().getCurrentUserID() as String? ?? "")
            data["user_image"] = UserDefaultModule.shared.getLoginData().user_image ?? ""
            data["user_name"] = self.userName
            data["message"] = self.textView.text!.html2String
            data["chat_type"] = "text"
            let chatData = ChatResultModel.init(fromJson: JSON(data))
            self.chatData.append(chatData)
            self.chatStackView.isHidden = false
            self.tableView.reloadData()
            self.scrollToBottom()
            /*
            self.loadSmartReply()
             */
            
            self.textView.text = ""
            print("self.textView.isFirstResponder:: \(self.textView.isFirstResponder)")
            if self.textView.isFirstResponder {
                self.textView.tag = 0
                self.textViewAct(self.textView)
            }
            else {
                self.textViewAct(self.textView)
                self.textView.text = Utility().language().value(forKey: "type_a_message") as? String ?? ""
            }
            
            textView.isScrollEnabled = false
            self.textViewHeightConst.constant = 45
        }
        else
        {
            let alert = UIAlertController(title: nil, message: "message should not empty", preferredStyle: .alert)
            alert.addAction(UIAlertAction(title: "OK", style: .cancel, handler: nil))
            self.present(alert, animated: true, completion: nil)
        }
    }
    
    func scrollToBottom() {
        DispatchQueue.main.async {
            if self.chatData.count > 0 {
                let indexPath = IndexPath(
                    row: (self.chatData.count),
                    section: 0)
               self.tableView.scrollToRow(at: indexPath, at: .bottom, animated: true)
            }
        }
    }
}
extension ChatViewController: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        if textView.frame.height >= 100 {
            textView.isScrollEnabled = true
            self.textViewHeightConst.constant = 100
        }
        else {
            textView.isScrollEnabled = false
            self.textViewHeightConst.constant = textView.frame.height
        }
        
        //not needed just for reference
//        if textView.text.count > 0 && textView.tag == 1{
//            self.sendButton.isHidden = false
//            self.recordButton.isHidden = true
//        }
        
        if textView.text.count > 0{
            self.sendButton.isHidden = false
            //self.recordButton.isHidden = true
        }else{
            self.sendButton.isHidden = true
            //self.recordButton.isHidden = false
        }
        
        let requestDict = NSMutableDictionary()
        requestDict.setValue(self.listID, forKey: "listingId")
        requestDict.setValue(self.receiverID, forKey: "receiverId")
        requestDict.setValue(self.id, forKey: "inquiryId")
        requestDict.setValue((UserDefaultModule().getCurrentUserID() as String? ?? ""), forKey: "senderId")
        requestDict.setValue("type", forKey: "message")
        SocketClass.sharedInstance.sendTypingStatus(requestDict: requestDict)
    }
    func textViewDidBeginEditing(_ textView: UITextView) {
        textViewAct(textView)
    }
    func textViewDidEndEditing(_ textView: UITextView) {
        textViewAct(textView)
        textViewDidChange(textView)
        
    }
    func textView(_ textView: UITextView, shouldChangeTextIn range: NSRange, replacementText text: String) -> Bool {
            
            if Utility.shared.checkEmptyWithString(value: textView.text!+text) {
                if text == "\n" {
                    textView.resignFirstResponder()
                    return false
                }
            }else{
                if let char = text.cString(using: String.Encoding.utf8) {
                    let isBackSpace = strcmp(char, "\\b")
                    if (isBackSpace == -92) && (textView.text.count == 1) {

                        return true
                    }

                }

            }
            return true
    }
    
    
    func textViewAct(_ textView: UITextView) {
        if textView.tag == 0 {
            textView.text = ""
            self.sendButton.isHidden = true
           // self.recordButton.isHidden = false
            textView.tag = 1
        }
        else {
            if textView.text == "" && textView.tag == 1{
                textView.text = Utility().language().value(forKey: "write_a_message") as? String ?? ""
                textView.tag = 0
                self.sendButton.isHidden = true
                //self.recordButton.isHidden = false
            }
            else {
            
                self.sendButton.isHidden = false
               // self.recordButton.isHidden = true
                
            }
        }
    }
}


//not needed just for reference
//    func textViewDidChange(_ textView: UITextView) {
//
//        if textView.frame.height >= 100 {
//            self.sendButton.isHidden = false
//            self.recordButton.isHidden = true
//            textView.isScrollEnabled = true
//            self.textViewHeightConst.constant = 100
//        }
//        else {
//
//            textView.isScrollEnabled = false
//            self.textViewHeightConst.constant = textView.frame.height
//        }
//        let requestDict = NSMutableDictionary()
//        requestDict.setValue(self.listID, forKey: "listingId")
//        requestDict.setValue(self.receiverID, forKey: "receiverId")
//        requestDict.setValue(self.id, forKey: "inquiryId")
//        requestDict.setValue(UserDefaultModule().getCurrentUserID()!, forKey: "senderId")
//        requestDict.setValue("type", forKey: "message")
//        SocketClass.sharedInstance.sendTypingStatus(requestDict: requestDict)
//    }
//    func textViewDidBeginEditing(_ textView: UITextView) {
//        textViewAct(textView)
//    }
//    func textViewDidEndEditing(_ textView: UITextView) {
//        textViewAct(textView)
//        textViewDidChange(textView)
//
//    }
//    func textViewAct(_ textView: UITextView) {
//        if textView.tag == 0 {
//            textView.text = ""
//            textView.tag = 1
//
//        }
//        else {
//            if textView.text == "" && textView.tag == 1{
//                textView.text = Utility().language().value(forKey: "write_a_message") as? String ?? ""
//                textView.tag = 0
//                // voice addon
//                self.sendButton.isHidden = true
//                self.recordButton.isHidden = false
//            }
//        }
//    }
//}
extension ChatViewController: UITableViewDelegate, UITableViewDataSource {
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return self.chatData.count + 1
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 0
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        if indexPath.row == 0 {
            let cell = tableView.dequeueReusableCell(withIdentifier: "ProfileTabelCell") as! ProfileTabelCell
            cell.listIcon.isHidden = true
            
            if self.status.lowercased() == "claimed"{
                switch self.claim_status{
                case "requested":
                    cell.listName.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: Utility().language().value(forKey: "claim_request") as? String ?? self.status.lowercased())
                case "approved":
                    cell.listName.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: Utility().language().value(forKey: "claim_approved") as? String ?? self.status.lowercased())
                case "declined":
                    cell.listName.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: Utility().language().value(forKey: "claim_declined") as? String ?? self.status.lowercased())
                default:
                    if self.status == "Cancelled" {
                        cell.listName.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: self.status)
                    }else{
                        cell.listName.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: self.status.lowercased())
                    }
                
                }
            
                
            }else{
                if self.status == "Cancelled" {
                    cell.listName.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: self.status)
                }else{
                    cell.listName.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: self.status.lowercased())
                }
            }
        
            
            cell.detailLabel.isHidden = false
            cell.detailLabel.config(color: UIColor(named: "accent") ?? .white, font: regularFont, align: .right, text: "check")
            cell.detailLabel.isUserInteractionEnabled = true
            cell.detailLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.checkLabelAct)))
            
            return cell
        }
        else {
            print("typing :\(self.chatData[indexPath.row-1].chatType)")
            // gif addon
           // if self.chatData[indexPath.row-1].chatType == "text" || self.chatData[indexPath.row-1].chatType == "" {
                
                let cell = tableView.dequeueReusableCell(withIdentifier: "ChatTableViewCell") as! ChatTableViewCell
                cell.selectionStyle = .none
                if self.chatData.count > (indexPath.row - 1) {
                    cell.loadData(self.chatData[indexPath.row - 1])
                    cell.account_status = self.account_status
                    let userID = "\((UserDefaultModule().getCurrentUserID() ?? ""))"
                    if "\(self.chatData[indexPath.row - 1].userId ?? 0)" != userID {
                        
                        cell.translateButton.isHidden = true
                        /*
                    //Chat Translate
                if SwiftGoogleTranslate.shared.selectdLanguage.language.lowercased() == "none"  || SwiftGoogleTranslate.shared.selectdLanguage.language.lowercased() == "" {
                        cell.translateButton.isHidden = true
                    }
                    else {
                        cell.translateButton.isHidden = false
                    }
                      */
                    }
                    else {
                        cell.translateButton.isHidden = true
                    }
                         
                }
                if self.chatData.count > 2 {
                    if self.chatData.count > indexPath.row+2, self.chatData[indexPath.row].userId == self.chatData[indexPath.row+2].userId {
                        cell.profileImageView.image = nil
                    }
                }
                cell.refreshChat = {
                    self.tableView.beginUpdates()
                    if self.chatData.count > (indexPath.row - 1) {
                        self.chatData[(indexPath.row - 1)].message = cell.titleLabel.text!
                    }
                    self.tableView.endUpdates()
                }
                cell.layoutIfNeeded()
                return cell
                
           // }

            
            
            
            /*
            // audio
            else if self.chatData[indexPath.row-1].chatType == "audio" {
                
                let cell = tableView.dequeueReusableCell(withIdentifier: "VoiceTableViewCell") as! VoiceTableViewCell
                
                cell.selectionStyle = .none
                cell.playButton.tag = indexPath.row - 1
                cell.progressSlider.tag = indexPath.row - 1
                cell.progressSlider.addTarget(self, action: #selector(sliderAct(_:)), for: .valueChanged)
                cell.playButton.addTarget(self, action: #selector(self.AudioButtonAct(_:)), for: .touchUpInside)
                if self.chatData.count > (indexPath.row - 1) {
                    cell.loadData(self.chatData[indexPath.row - 1])
                }
                cell.bgViewBottomConst.constant = 20
                if self.chatData.count > 2 {
                    if self.chatData.count > indexPath.row+2, self.chatData[indexPath.row].userId == self.chatData[indexPath.row+2].userId {
                        cell.profileImageView.image = nil
                        cell.bgViewBottomConst.constant = 0
                    }
                }
                cell.layoutIfNeeded()
                return cell
                 
            }
             */
            
            /*
            else{
                
                // gif addon
                let cell = tableView.dequeueReusableCell(withIdentifier: "EmojiTableViewCell") as! EmojiTableViewCell
                
                cell.selectionStyle = .none
                if self.chatData.count > (indexPath.row-1) {
                   cell.loadData(self.chatData[indexPath.row-1])
                }
                cell.bgViewBottomConst.constant = 20
                if self.chatData.count > 2 {
                    if self.chatData.count > indexPath.row+2, self.chatData[indexPath.row].userId == self.chatData[indexPath.row+2].userId {
                        cell.profileImageView.image = nil
                        cell.bgViewBottomConst.constant = 0
                    }
                }
                cell.layoutIfNeeded()
                return cell
            
            }
             */
             
        }
    }
    @objc func sliderAct(_ sender: UISlider) {
        
        let currentValue: Float = Float(sender.value)
        
        if self.selectedAudio == "\(sender.tag)" {
            audioPlayer.currentTime = TimeInterval(currentValue)
            //timer = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(self.updateUIWithTimer(_:)), userInfo: [sender.tag], repeats: true)
        }
    }
    @objc func checkLabelAct() {
        if let viewController = self.navigationController?.previousViewController, viewController is ReviewAndPayViewController {
            self.navigationController?.popViewController(animated: true)
        }
        else {
            if self.account_status != "deleted"{
                let pageObj = ReviewAndPayViewController()
                pageObj.id = id
                pageObj.order_id = "\(self.viewModel.chatModel?.orderId ?? 0)"
                pageObj.type = "inquiry"
                pageObj.acceptDelegate = self
                pageObj.inbox_result = self.inbox_result
                self.navigationController?.pushViewController(pageObj, animated: true)
            }else{
                print("toast of check button")
                self.view.makeToast(Utility().language().value(forKey: "deleted_account_chat") as? String ?? "Account has been deleted")
            }
            
        }
    }
    func tableView(_ tableView: UITableView, willDisplay cell: UITableViewCell, forRowAt indexPath: IndexPath) {
        print(self.chatData)
        if indexPath.row == 0 && isFound == true && self.chatData.count >= limit{
            self.refresh(refreshControl)
        }
    }
}

extension ChatViewController: GetStatusUpdate{
    func getAcceptStatus() {
        self.loadData()
    }
    
    
}

extension ChatViewController: socketClassDelegate {
    
    func gotSocketInfo(dict: Array<Any>) {
        print("socket_status_receiverside:\(SocketClass.sharedInstance.isConnected)")
        let chatData = dict
        for chat in chatData {
            print("socket_status_receiverside:\(SocketClass.sharedInstance.isConnected)")
            let typingRes = SocketChatModel.init(fromJson: JSON(chat))
            var data: [String: Any] = [:]
            if "\(typingRes.receiver ?? 0)" == "\((UserDefaultModule().getCurrentUserID()!))" && typingRes.message != "type" && typingRes.message != "untype"
                 {
                print("socket_status_receiverside:\(SocketClass.sharedInstance.isConnected)")
                data["chat_id"] = typingRes.inquiry
                data["date"] = 0
                data["time"] = 0
                data["user_id"] = typingRes.sender
                data["user_image"] = self.receiverImage
                data["user_name"] = self.userName
                data["message"] = typingRes.message
                data["chat_type"] = typingRes.chatType
            
                
                //Chat Translate
                /*
                if SwiftGoogleTranslate.shared.selectdLanguage.language.lowercased() != "none" && SwiftGoogleTranslate.shared.selectdLanguage.language.lowercased() != ""{
                    SwiftGoogleTranslate.shared.translate(msg: typingRes.message) { (message) in
                        if message != "error" {
                            data["message"] = message
                        }
                        DispatchQueue.main.async {
                            print("socket_status_receiverside:\(SocketClass.sharedInstance.isConnected)")
                            let chatData = ChatResultModel.init(fromJson: JSON(data))
                            self.chatData.append(chatData)
                            self.chatStackView.isHidden = false
                            self.offset = 0
                            self.isFound = true
                            self.tableView.reloadData()
                            self.scrollToBottom()
                            self.loadSmartReply()
                        }
                    }
                }
                else
                {
                    print("socket_status_receiverside:\(SocketClass.sharedInstance.isConnected)")
                    let chatData = ChatResultModel.init(fromJson: JSON(data))
                    self.chatData.append(chatData)
                    self.chatStackView.isHidden = false
                    self.offset = 0
                    self.isFound = true
                    self.tableView.reloadData()
                    self.scrollToBottom()
                    self.loadSmartReply()
                }
                 */
                
                let chatData = ChatResultModel.init(fromJson: JSON(data))
                self.chatData.append(chatData)
                self.chatStackView.isHidden = false
                self.offset = 0
                self.isFound = true
                self.tableView.reloadData()
                self.scrollToBottom()
                /*
                self.loadSmartReply()
                 */
                
            }
            else if "\(typingRes.receiver ?? 0)" == "\((UserDefaultModule().getCurrentUserID()!))" {
                if typingRes.message == "type" {
                    self.TableViewLoadAnimation(1)
                }
                else if typingRes.message == "untype" {
                    self.TableViewLoadAnimation(0)
                }
            }
        }
    }
}


/*
// gif addon
extension ChatViewController: GiphyDelegate {
    func didSelectMedia(giphyViewController: GiphyViewController, media: GPHMedia) {
        giphyViewController.dismiss(animated: true, completion: { [weak self] in
            
            let gifURL : String = media.url(rendition: .fixedWidth, fileType: .gif)!
            print(gifURL)
            self?.sendGif(gifURL)
            //            self?.uploadGif(url: gifURL)
            
        })
        GPHCache.shared.clear()
    }
    func sendGif(_ url: String) {
        let requestDict = NSMutableDictionary()
        requestDict.setValue(self.listID, forKey: "listingId")
        requestDict.setValue(self.receiverID, forKey: "receiverId")
        requestDict.setValue(self.id, forKey: "inquiryId")
        requestDict.setValue(UserDefaultModule().getCurrentUserID()!, forKey: "senderId")
        requestDict.setValue(url, forKey: "message")
        
        requestDict.setValue("gif", forKey: "chat_type")
        SocketClass.sharedInstance.sendMsg(requestDict: requestDict)
        
        self.viewModel.sendChatData(user_id: "\((UserDefaultModule().getCurrentUserID()!))", message: url, receiverId: self.receiverID, listingId: self.listID,id: self.id,chat_type: "gif", audio_duration: "", onSuccess: { (success) in
            print(success)
            if (self.viewModel.sendChatModel?.status ?? false) {
                if let result = self.viewModel.sendChatModel?.result {
                }
            }
        }) { (failure) in
            print(failure)
        }
        // Send chat Act
        var data: [String: Any] = [:]
        data["chat_id"] = self.id
        let timezoneOffset =  TimeZone.current.secondsFromGMT()
        let epochDate = (Date().timeIntervalSince1970)
        let localDate = (epochDate + Double(timezoneOffset))
        data["date"] = localDate
        data["time"] = epochDate
        data["user_id"] = UserDefaultModule().getCurrentUserID()!
        data["user_image"] = UserDefaultModule.shared.getLoginData().user_image ?? ""
        
        data["user_name"] = self.userName
        data["message"] = url
        data["audio_duration"] = ""
        data["chat_type"] = "gif"
        
        let chatData = ChatResultModel.init(fromJson: JSON(data))
        self.chatData.append(chatData)
        self.chatStackView.isHidden = false
        self.tableView.reloadData()
        self.scrollToBottom()
        // smartreply addon
        self.loadSmartReply()
        
    }
    
    func didDismiss(controller: GiphyViewController?) {
        GPHCache.shared.clear()
    }
}
*/

/*
extension ChatViewController: RecordViewDelegate, AVAudioRecorderDelegate, AVAudioPlayerDelegate {
    func onStart() {
        //self.view.isUserInteractionEnabled = false
        self.textView.isHidden = true
        self.sendButton.isHidden = true
        self.gifbtn.isHidden = true
        self.recordView.isHidden = false
        
        print("onStart")
        self.stopAudio()
        self.isCancel = false
        startRecording()
        
    }
    func getDocumentsDirectory() -> URL {
        let paths = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)
        return paths[0]
    }
    func startRecording() {
        let audioFilename = getDocumentsDirectory().appendingPathComponent("recording.m4a")

        let settings = [
            AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
            AVSampleRateKey: 12000,
            AVNumberOfChannelsKey: 1,
            AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
        ]
        
        do {
            audioRecorder = try AVAudioRecorder(url: audioFilename, settings: settings)
            audioRecorder.delegate = self
            audioRecorder.record()
            
        } catch {
            finishRecording(success: false)
        }
    }
    func finishRecording(success: Bool) {
        audioRecorder.stop()
        audioRecorder = nil
       // self.view.isUserInteractionEnabled = true
    }
    func onCancel() {
      //  self.view.isUserInteractionEnabled = true
        self.isCancel = true
        print("onCancel")
                self.textView.isHidden = false
                self.recordView.isHidden = true
        self.sendButton.isHidden = true
        
        self.gifbtn.isHidden = !IS_GIF
        audioRecorder.deleteRecording()
        self.finishRecording(success: true)
    }
    
    func onFinished(duration: CGFloat) {
        print("onFinished")
        if(duration > 0.0){
            self.recordView.isHidden = true
            self.textView.isHidden = false
            self.sendButton.isHidden = true
            self.gifbtn.isHidden = !IS_GIF
            let myIntValue = Int(duration)
            let min = myIntValue/60
            let sec = myIntValue%60
            var minstr="\(min)"
            var secstr="\(sec)"
            if(min<10){
                minstr = "0\(min)"
            }
            if(sec<10){
                secstr = "0\(sec)"
            }
            audioduration = minstr+":"+secstr
            finishRecording(success: false)
        }else{
            textView.resignFirstResponder()
            self.recordView.isHidden = true
            self.textView.isHidden = false
            self.sendButton.isHidden = true
            //self.recordButton.isHidden = false
            self.gifbtn.isHidden = false
            //self.showAlert1(title: "", message: "Hold_release")
        }
       // self.view.isUserInteractionEnabled = true
    }
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if !self.isCancel {
            do {
                print("recorder.url : \(recorder.url)")
                let audioData = try Data(contentsOf: recorder.url)
                print("REQUESTimgData : \(audioData)")
                //self.createSpinnerView(child)
                
                CallParsingFunction().uploadDoc(url: UPLOAD_AUDIO, fileData: audioData, uploaddoctype: recorder.url.pathExtension, fileName: recorder.url.path, type: "audio") {  (Response) in
                    print(Response)
                    
                    let status = Response.value(forKey: "status") as? String
                    print ("siva \(status)")
                    
                    if status != "false" {
                        
                        let audio_up = Response.value(forKey: "Audio") as? NSDictionary
                        self.upload_audio = audio_up?.value(forKey: "View_url") as? String ?? ""
                        print("audio: \(self.upload_audio)")
                        
                    }
                    let requestDict = NSMutableDictionary()
                    requestDict.setValue(self.listID, forKey: "listingId")
                    requestDict.setValue(self.receiverID, forKey: "receiverId")
                    requestDict.setValue(self.id, forKey: "inquiryId")
                    requestDict.setValue(UserDefaultModule().getCurrentUserID()!, forKey: "senderId")
                    requestDict.setValue(self.upload_audio, forKey: "message")
                    requestDict.setValue("audio", forKey: "chat_type")
                    requestDict.setValue(self.audioduration, forKey: "audio_duration")
                    SocketClass.sharedInstance.sendMsg(requestDict: requestDict)
                    self.sendAudio(self.upload_audio)
                    DispatchQueue.main.async {
                        _ = self.dowloadFile(audioString: (self.upload_audio), message: "audiomsg")
                    }
                    // self.removeSpinnerView(self.child)
                    self.viewModel.sendChatData(user_id: "\((UserDefaultModule().getCurrentUserID()!))", message: self.upload_audio, receiverId: self.receiverID, listingId: self.listID,id: self.id, chat_type: "audio", audio_duration: self.audioduration, onSuccess: { (success) in
                        print(success)
                        if (self.viewModel.sendChatModel?.status ?? false) {
                        }
                    }) { (failure) in
                        print(failure)
                    }
                } onFailure: {
                    (failure) in
                    //                self.removeSpinnerView(self.child)
                }
                
            } catch {
                print("Unable to load data: \(error)")
            }
        }
    }
    func sendAudio(_ url: String) {
        // Send chat Act
        var data: [String: Any] = [:]
        data["chat_id"] = self.id
        let timezoneOffset =  TimeZone.current.secondsFromGMT()
        let epochDate = (Date().timeIntervalSince1970)
        let localDate = (epochDate + Double(timezoneOffset))
        data["date"] = localDate
        data["time"] = epochDate
        data["user_id"] = UserDefaultModule().getCurrentUserID()!
        data["user_image"] = UserDefaultModule.shared.getLoginData().user_image
        data["user_name"] = self.userName
        data["message"] = url
        data["audio_duration"] = self.audioduration
        data["chat_type"] = "audio"
        
        let chatData = ChatResultModel.init(fromJson: JSON(data))
        self.chatData.append(chatData)
        self.chatStackView.isHidden = false
        self.tableView.reloadData()
        
        self.scrollToBottom()
        self.loadSmartReply()
    }
    func audioPlayerDecodeErrorDidOccur(_ player: AVAudioPlayer, error: Error?) {
        print("error playing \(String(describing: error?.localizedDescription))")
    }
    func onAnimationEnd() {
        self.recordView.isHidden = true
        self.textView.isHidden = false
        self.gifbtn.isHidden = !IS_GIF
        //when Trash Animation is Finished
        print("onAnimationEnd")
    }
    @objc func AudioButtonAct(_ sender: UIButton) {
        
        self.textView.resignFirstResponder()
        print("tagggg: \(sender.tag)")
        if "\(sender.tag)" != self.selectedAudio && self.selectedAudio != "" {
            self.stopAudio()
        }
        print("tagggg2: \(self.chatData.count)")
        if let cell = self.tableView.cellForRow(at: IndexPath(row: sender.tag+1 , section: 0)) as? VoiceTableViewCell,sender.tag  < self.chatData.count {
            
            let chatData = self.chatData[sender.tag]
            cell.playButton.isHidden = true
            cell.loaderView.isHidden = false
            cell.loaderView.startAnimating()
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                let audioMessage = chatData.message
                print ("audiomessage: \(audioMessage)")
                //                if !chatData.message.contains("file:") {
                //                    audioMessage = chatData.message
                //                }
                let urlstr = self.dowloadFile(audioString: audioMessage ?? "", message: "audiomsg")
                let escapedString = urlstr.addingPercentEncoding(withAllowedCharacters: .urlQueryAllowed)
                let audioURL = URL(string:escapedString!)
                do {
                    try AVAudioSession.sharedInstance().setCategory(AVAudioSession.Category.playAndRecord, mode: AVAudioSession.Mode.voiceChat, options: .mixWithOthers)
                    try AVAudioSession.sharedInstance().overrideOutputAudioPort(.none)
                    try AVAudioSession.sharedInstance().setActive(true)
                    let imageData = try Data(contentsOf: audioURL!)
                    self.audioPlayer = try AVAudioPlayer.init(data: imageData)
                    print("duration \(cell.progressSlider.value)")
                    self.audioPlayer.delegate = self
                    self.audioPlayer.volume = 100
                    cell.loaderView.stopAnimating()
                    cell.loaderView.isHidden = true
                    cell.playButton.isHidden = false
                    if self.counter == 0 {
                        // siva pointout
                        cell.playButton.setImage(#imageLiteral(resourceName: "pause2"), for: .normal)
                        // Start Timer
                        self.timer = Timer.scheduledTimer(timeInterval: 0.1, target: self, selector: #selector(self.updateUIWithTimer(_:)), userInfo: [sender.tag], repeats: true)
                        let currentValue: Float = Float(cell.progressSlider.value ?? 0.1)
                        self.audioPlayer.currentTime = TimeInterval(currentValue)
                        self.audioPlayer.play()
                        self.counter = 1
                        self.selectedAudio = "\(sender.tag)"
                    }
                    else {
                        if self.selectedAudio == "\(sender.tag)" {
                            self.selectedAudio = "\(sender.tag)"
                            self.stopAudio()
                        }
                        //                        else {
                        //
                        //                        }
                    }
                } catch {
                    print("Speaker error : \(error)")
                }
            }
        }
    }
    @objc func updateUIWithTimer(_ timer: Timer){
        //            if info[0] as? Int ?? 0 == tag
        if selectedAudio != "" {
            print("Check player State")
            if audioPlayer.isPlaying {
                if let row = Int(self.selectedAudio), let cell = self.tableView.cellForRow(at: IndexPath(row: row+1, section: 0)) as? VoiceTableViewCell {
                    cell.progressSlider.value = Float(audioPlayer.currentTime)
                    let myIntValue = Int(audioPlayer.currentTime)
                    let min = myIntValue/60
                    let sec = myIntValue%60
                    var minstr="\(min)"
                    var secstr="\(sec)"
                    if(min<10){
                        minstr = "0\(min)"
                    }
                    if(sec<10){
                        secstr = "0\(sec)"
                    }
                    cell.titleLabel.text = minstr+":"+secstr
                    if(audioPlayer.currentTime == audioPlayer.duration) {
                        print("stopTimer")
                        timer.invalidate()
                        //                timer = nil
                    }
                    audioPlayer.updateMeters()
                    cell.progressSlider.clipsToBounds = true
                }
            }
            else {
                print("not Start Playing")
            }
        }
    }
    func dowloadFile(audioString:String, message: String) -> String {
        
        if let url = URL.init(string:audioString){
            let documentsDirectoryURL =  FileManager.default.urls(for: .documentDirectory, in: .userDomainMask).first!
            
            // lets create your destination file url
            let destinationUrl = documentsDirectoryURL.appendingPathComponent(url.lastPathComponent)
            // Print(destinationUrl)
            
            // to check if it exists before downloading it
            if FileManager.default.fileExists(atPath: destinationUrl.path) {
                // Print("The file already exists at path")
                return destinationUrl.absoluteString
                // if the file doesn't exist
            } else {
                
                // you can use NSURLSession.sharedSession to download the data asynchronously
                let group = DispatchGroup()
                group.enter()
                print("Hii")
                URLSession.shared.downloadTask(with: url, completionHandler: { (location, response, error) -> Void in
                    guard let location = location, error == nil else { return }
                    do {
                        // after downloading your file you need to move it to your destination url
                        try FileManager.default.moveItem(at: location, to: destinationUrl)
                        group.leave()
                        // Print("File moved to documents folder \(destinationUrl)")
                    } catch let error as NSError {
                        group.leave()
                        print("localerror \(error)")
                    }
                }).resume()
                group.wait()
                print("Hello")
                return destinationUrl.absoluteString
            }
        }
        else {
            return ""
        }
    }
    func stopAudio() {
        if let row = Int(self.selectedAudio), let cell = self.tableView.cellForRow(at: IndexPath(row: row+1, section: 0)) as? VoiceTableViewCell {
            // siva point out
            cell.playButton.setImage(#imageLiteral(resourceName: "Play_png"), for: .normal)
            self.audioPlayer.stop()
            self.timer.invalidate()
            self.counter = 0
            self.selectedAudio = ""
        }
    }
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        self.timer.invalidate()
        self.counter = 0
        if let row = Int(self.selectedAudio), let cell = self.tableView.cellForRow(at: IndexPath(row: row+1, section: 0)) as? VoiceTableViewCell {
            self.stopAudio()
            cell.progressSlider.value = 0.0
            cell.titleLabel.text = self.chatData[row].audioDuration
            self.selectedAudio = ""
        }
    }
    func configRecordView() {
        /*
        recordButton.setImage(UIImage(named: "microphone")?.withRenderingMode(.alwaysTemplate), for: .normal)
        recordButton.imageEdgeInsets = UIEdgeInsets(top: 5, left: 5, bottom: 5, right: 5)
        recordButton.tintColor = UIColor(named: "accent")
        
        
        self.recordView.isHidden = true
        self.sendButton.isHidden = true
        recorderView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(recorderView)
        
        recorderView.trailingAnchor.constraint(equalTo: recordView.trailingAnchor, constant: -15).isActive = true
        recorderView.leadingAnchor.constraint(equalTo: recordView.leadingAnchor, constant: 15).isActive = true
        recorderView.topAnchor.constraint(equalTo: recordView.topAnchor, constant: 0).isActive = true
        recorderView.bottomAnchor.constraint(equalTo: recordView.bottomAnchor, constant: 0).isActive = true
        
        //        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
        //           recorderView.isArabic = true
        //        }
        //        else {
        //            recorderView.isArabic = false
        //        }
        recorderView.isSoundEnabled = true
        
        self.recordButton.recordView = recorderView
        recorderView.delegate = self
        recorderView.slideToCancelArrowImage = nil
        
        recorderView.slideToCancelText = Utility().language().value(forKey: "slide_cancel") as? String ?? "slide_cancel"
        
        recorderView.durationTimerColor = UIColor(named: "negative") ?? .white
        recorderView.slideToCancelTextColor = UIColor(named: "negative") ?? .white
        recordingSession = AVAudioSession.sharedInstance()
        do {
            try recordingSession.setCategory(.playAndRecord, mode: .default)
            try recordingSession.setActive(true)
            recordingSession.requestRecordPermission() { [unowned self] allowed in
            }
        } catch {
            // failed to record!
        }
        */
    }
}

*/


/*

// smart reply addon
extension ChatViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.smartReplyArray.count
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        guard let cell: SmartReplyCollectionViewCell = Bundle.main.loadNibNamed("SmartReplyCollectionViewCell", owner: self,options: nil)?.first as? SmartReplyCollectionViewCell else {
            return CGSize.zero
        }
        cell.smartReplyLabel.text = self.smartReplyArray[indexPath.row].text
        cell.setNeedsLayout()
        cell.layoutIfNeeded()
        let size: CGSize = cell.contentView.systemLayoutSizeFitting(UIView.layoutFittingCompressedSize)
        return CGSize(width: size.width, height: 50)
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "SmartReplyCollectionViewCell", for: indexPath) as! SmartReplyCollectionViewCell
        cell.smartReplyLabel.text = self.smartReplyArray[indexPath.row].text
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        let requestDict = NSMutableDictionary()
        requestDict.setValue(self.listID, forKey: "listingId")
        requestDict.setValue(self.receiverID, forKey: "receiverId")
        requestDict.setValue(self.id, forKey: "inquiryId")
        requestDict.setValue((UserDefaultModule().getCurrentUserID() as String? ?? ""), forKey: "senderId")
        requestDict.setValue(self.smartReplyArray[indexPath.row].text, forKey: "message")
        requestDict.setValue("text", forKey: "chat_type")
        //        requestDict.setValue("", forKey: "audio_duration")
        SocketClass.sharedInstance.sendMsg(requestDict: requestDict)
        self.viewModel.sendChatData(user_id: "\(UserDefaultModule().getCurrentUserID() as String? ?? "")", message: self.smartReplyArray[indexPath.row].text, receiverId: self.receiverID, listingId: self.listID,id: self.id,chat_type: "text", audio_duration: "", onSuccess: { (success) in
            print(success)
        }) { (failure) in
            print(failure)
        }
        // Send chat Act
        var data: [String: Any] = [:]
        data["chat_id"] = self.id
        let timezoneOffset =  TimeZone.current.secondsFromGMT()
        let epochDate = (Date().timeIntervalSince1970)
        let localDate = (epochDate + Double(timezoneOffset))
        data["date"] = localDate
        data["time"] = epochDate
        data["user_id"] = (UserDefaultModule().getCurrentUserID() as String? ?? "")
        data["user_image"] = UserDefaultModule.shared.getLoginData().user_image ?? ""
        data["user_name"] = self.userName
        data["message"] = self.smartReplyArray[indexPath.row].text
        let chatData = ChatResultModel.init(fromJson: JSON(data))
        self.chatData.append(chatData)
        self.chatStackView.isHidden = false
        self.tableView.reloadData()
        self.scrollToBottom()
        self.loadSmartReply()
    }
}
 */




extension String {

    func removingAllWhitespaces() -> String {
        return removingCharacters(from: .whitespaces)
    }

    func removingCharacters(from set: CharacterSet) -> String {
        var newString = self
        newString.removeAll { char -> Bool in
            guard let scalar = char.unicodeScalars.first else { return false }
            return set.contains(scalar)
        }
        return newString
    }
}



extension UIView{
    func specificCornerRadius1(radius:Int)  {
        let rectShape = CAShapeLayer()
        rectShape.bounds = self.frame
        rectShape.position = self.center
        rectShape.path = UIBezierPath(roundedRect: self.bounds, byRoundingCorners: [ .topLeft, .topRight], cornerRadii: CGSize(width: radius, height: radius)).cgPath
//        self.layer.backgroundColor = UIColor.green.cgColor
        //Here I'm masking the textView's layer with rectShape layer
        self.layer.mask = rectShape
    }
}
