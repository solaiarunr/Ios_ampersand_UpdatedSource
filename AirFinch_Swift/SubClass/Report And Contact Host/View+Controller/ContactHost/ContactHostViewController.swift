//
//  ContactHostViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 16/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class ContactHostViewController: UIViewController {
    
    @IBOutlet weak var stackViewBottomConst: NSLayoutConstraint!
    @IBOutlet weak var sendButton: UIButton!
    @IBOutlet weak var messageTextView: UITextView!
    @IBOutlet weak var messageTitleLabel: UILabel!
    @IBOutlet weak var listImageView: UIImageView!
    @IBOutlet weak var guestCountLabel: UILabel!
    @IBOutlet weak var dateLabel: UILabel!
    @IBOutlet weak var userNameLabel: UILabel!
    
    var guestCount = 1
    var startDate = ""
    var endDate = ""
    var booking_timing = ""
    var type = ""
    var id = ""
    var detailsModel: ViewDetailsModel?
    var viewModel = ReviewAndPayViewModel()
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.configUI()
    }
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    func configUI() {
        self.guestCountLabel.isHidden = true
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(sender:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(sender:)), name: UIResponder.keyboardWillHideNotification, object: nil)
        
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: "", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        
        self.userNameLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: headerFont, align: .left, text: "")
        self.dateLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .left, text: "")
        self.guestCountLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .left, text: "")
        self.messageTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: headerFont, align: .left, text: "message")
        self.messageTextView.config(color: UIColor(named: "") ?? .white, font: regularFont, align: .left, text: "share_trips_host")
        self.messageTextView.textColor = UIColor(named: "fifth_text") ?? .white
        self.messageTextView.textContainerInset = UIEdgeInsets.zero
        self.messageTextView.textContainer.lineFragmentPadding = 0
        self.messageTextView.addDoneButtonOnKeyboard()
        
        self.sendButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "send_message")
        self.sendButton.backgroundColor = UIColor(named: "accent") ?? .white
        self.sendButton.cornerMiniumRadius()
        self.loadData()
    }
    @objc func keyboardWillShow(sender: NSNotification) {
        let info = sender.userInfo!
        let keyboardFrame: CGRect = (info[UIResponder.keyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        self.stackViewBottomConst.constant = keyboardFrame.height - 90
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
        /*
        self.userNameLabel.text = self.detailsModel?.result.hostName ?? ""
        self.listImageView.sd_setImage(with: URL(string: self.detailsModel?.result.listPhotos.first?.imageUrl ?? ""), placeholderImage:nil)
        self.listImageView.contentMode = .scaleAspectFill
        //self.guestCountLabel.text = "\(self.guestCount) \(Utility().language().value(forKey: "guests") as? String ?? "")"
        var dateString = ""
        let dateForm = DateFormatter()
        dateForm.dateFormat = "dd-MM-yyyy"

        let start = dateForm.date(from: self.startDate) ?? Date()
        let end = dateForm.date(from: self.endDate) ?? Date()
        print("startDate:\(startDate) endDate:\(endDate)")
        print("startDate:1:\(start) endDate1:\(end)")
        if (self.detailsModel?.result.durationType ?? "") == "perhour" {
            dateForm.dateFormat = "dd/MM/YYYY"
            dateString = "\(dateForm.string(from: start)) - \(self.booking_timing)"
        }
        else {
            dateString = "\((dateForm.string(from: start))) - \((dateForm.string(from: end)))"
        }
        self.dateLabel.text = dateString
        */
        
        self.userNameLabel.text = self.detailsModel?.result.hostName ?? ""
        self.listImageView.sd_setImage(with: URL(string: self.detailsModel?.result.listPhotos.first?.imageUrl ?? ""), placeholderImage:nil)
        self.listImageView.contentMode = .scaleAspectFill
        let start = convertDate(date: self.startDate, dateFormat: "MM/dd/yyyy HH:mm", convertFormat: "MM/dd/yyyy hh:mm a")
        let end = convertDate(date: self.endDate, dateFormat: "MM/dd/yyyy HH:mm", convertFormat: "MM/dd/yyyy hh:mm a")
        print("startDate:\(self.startDate) endDate:\(self.endDate)")
        print("start:\(start) end:\(end)")
        let dateString = "\(start) - \(end)"
        self.dateLabel.text = dateString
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
    
    @IBAction func sendButtonAct(_ sender: UIButton) {
        if self.messageTextView.tag == 0 {
            self.view.makeToast(Utility().language().value(forKey: "message_should_not_empty") as? String ?? "message_should_not_empty")
        }
        else {
            self.view.endEditing(COREVIDEO_TRUE)
            Utility().startAnimation(viewController: self)

            self.viewModel.contactHostData(user_id: (UserDefaultModule().getCurrentUserID() as String? ?? ""), host_id: "\(self.detailsModel?.result.hostId ?? 0)", message: self.messageTextView.text!, list_id: "\(self.detailsModel?.result.listId ?? 0)", start_date: self.startDate, end_date: self.endDate, guest_count: "\(self.guestCount)", duration_type: "\(self.detailsModel?.result.durationType ?? "")", bookingtime: self.booking_timing, onSuccess: { (success) in
                if self.viewModel.settingData?.result ?? "" == "Message sent successfully" {
                    self.view.makeToast(Utility().language().value(forKey: "message_send_successfully") as? String ?? "")
                }
                else {
                    self.view.makeToast(self.viewModel.settingData?.result ?? "")
                }
                Utility().stopAnimation(viewController: self)

                
                if self.viewModel.settingData?.status ?? false {
                    self.view.addSubview(indicatorView)
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.5) {
                        self.navigationController?.popViewController(animated: true)
                    }
                }
                
            }) { (failure) in
                Utility().stopAnimation(viewController: self)
            }
        }
    }
    
}
extension ContactHostViewController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        textViewAct(textView)
    }
    func textViewDidEndEditing(_ textView: UITextView) {
        textViewAct(textView)
        textViewDidChange(textView)
        
    }
    func textViewDidChange(_ textView: UITextView) {
        
    }
    func textViewAct(_ textView: UITextView) {
        if textView.tag == 0 {
            textView.text = ""
            textView.textColor = UIColor(named: "TitleColor") ?? .white
            textView.tag = 1
        }
        else {
            if textView.text == "" && textView.tag == 1{
                textView.text = Utility().language().value(forKey: "write_a_message") as? String ?? ""
                textView.tag = 0
                textView.textColor = UIColor(named: "fifth_text") ?? .white
            }
        }
    }
}


func convertDate(date: String, dateFormat : String, convertFormat : String) -> String {
        let datetimeFormatOriginal = DateFormatter()
        datetimeFormatOriginal.dateFormat = dateFormat

        let convertedFormat = DateFormatter()
        convertedFormat.dateFormat = convertFormat

        if date == "" || date == "-" {
            return "-"
        }
        else {
            return convertedFormat.string(from: datetimeFormatOriginal.date(from: date)!)
        }
    }
