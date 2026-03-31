//
//  ReviewViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 17/03/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import Cosmos

class ReviewViewController: UIViewController {

    @IBOutlet weak var stackViewBottomConst: NSLayoutConstraint!
    @IBOutlet weak var wholeStackView: UIStackView!
    @IBOutlet weak var deviderView: UIView!
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var ratingView: CosmosView!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var DescLabel: UILabel!
    @IBOutlet weak var submitButton: UIButton!
    var keyboardHeight = Float(0)
    var viewModel = ReviewViewModel()
    var resModel: TripsResultModel?
    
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
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillShow(sender:)), name: UIResponder.keyboardWillShowNotification, object: nil)
        NotificationCenter.default.addObserver(self, selector: #selector(self.keyboardWillHide(sender:)), name: UIResponder.keyboardWillHideNotification, object: nil)

        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: "", fColor: "TitleColor", fontName: fontRegular18, imageName: "close", isLeft: true, vc: self, transparantView: false)
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.submitButton.config(color: UIColor(named: "White") ?? .white, font: regularFont, align: .center, title: "submit")
        self.submitButton.cornerMiniumRadius()
        self.submitButton.backgroundColor = UIColor(named: "accent") ?? .white
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: titleFont, align: .left, text: "how_was_your_stay")
        self.DescLabel.config(color: UIColor(named: "fifth_text") ?? .white, font: fontRegular12, align: .left, text: "review_desc")
//        self.ratingView.rating = 0
        self.textView.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "write_your_review")
        self.textView.textColor = UIColor(named: "fifth_text") ?? .white
        self.textView.textContainerInset = UIEdgeInsets.zero
        self.textView.textContainer.lineFragmentPadding = 0
        self.textView.addDoneButtonOnKeyboard()
        self.ratingView.rating = Double(self.resModel?.rating ?? "0") ?? 0
        if self.resModel?.review ?? "" != "" {
            self.textView.text = self.resModel?.review ?? ""
            self.textView.tag = 1
            self.textView.isScrollEnabled = true
        }
        

    }
    @objc func keyboardWillShow(sender: NSNotification) {
        let info = sender.userInfo!
        let keyboardFrame: CGRect = (info[UIResponder.keyboardFrameEndUserInfoKey] as! NSValue).cgRectValue
        self.keyboardHeight = Float(keyboardFrame.height)
        self.stackViewBottomConst.constant = CGFloat(self.keyboardHeight  - 55)
        
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
        self.viewDidLayoutSubviews()
    }
    @objc func keyboardWillHide(sender: NSNotification) {
        self.keyboardHeight = Float(0)
        self.stackViewBottomConst.constant = 15
        print(self.stackViewBottomConst.constant)
        UIView.animate(withDuration: 0.5, animations: { () -> Void in
            self.view.layoutIfNeeded()
        })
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
    @IBAction func submitButtonAct(_ sender: UIButton) {
        if self.ratingView.rating != 0 && self.textView.tag != 0 {
            Utility().startAnimation(viewController: self)

            self.viewModel.writeReview(user_id: (UserDefaultModule().getCurrentUserID() as String? ?? ""), list_id: "\(self.resModel?.listId ?? 0)", reservation_id: "\(self.resModel?.orderId ?? 0)", rating: "\(self.ratingView.rating)", review: "\(self.textView.text!)", onSuccess: { (success) in
                Utility().stopAnimation(viewController: self)
                self.navigationController?.popViewController(animated: true)
            }) { (failure) in
                Utility().stopAnimation(viewController: self)
            }
        }
        else {
            if self.ratingView.rating == 0 {
                self.view.makeToast(Utility().language().value(forKey: "enter_some_rating") as? String ?? "enter_some_rating")
            }
            else {
                self.view.makeToast(Utility().language().value(forKey: "enter_some_review") as? String ?? "enter_some_review")
            }
        }
    }
}
extension ReviewViewController: UITextViewDelegate {
    func textViewDidBeginEditing(_ textView: UITextView) {
        textViewAct(textView)
    }
    func textViewDidEndEditing(_ textView: UITextView) {
        textViewAct(textView)
        textViewDidChange(textView)
        
    }
    func textViewDidChange(_ textView: UITextView) {
        let guide = view.safeAreaLayoutGuide
        let height = guide.layoutFrame.size.height
//        if Float(self.wholeStackView.frame.height + 85) >= (Float(height) - self.keyboardHeight) {
//            textView.isScrollEnabled = true
//        }
//        else {
//            textView.isScrollEnabled = false
//        }
    }
    func textViewAct(_ textView: UITextView) {
        if textView.tag == 0 {
            textView.text = ""
            textView.textColor = UIColor(named: "TitleColor") ?? .white
            textView.tag = 1
        }
        else {
            if textView.text == "" && textView.tag == 1{
                textView.text = Utility().language().value(forKey: "write_your_review") as? String ?? ""
                textView.tag = 0
                textView.textColor = UIColor(named: "fifth_text") ?? .white
            }
        }
    }
}
