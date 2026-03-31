//
//  InviteFriends.swift
//  AirFinch_Swift
//
//  Created by HTS-SERVICETEAM on 31/10/18.
//  Copyright © 2018 BTMani. All rights reserved.
//

import UIKit
import ValidationComponents
import KSTokenView

class InviteFriends: UIViewController {
    
    @IBOutlet weak var tokenView: KSTokenView!
    @IBOutlet weak var inviteTitleLabel: UILabel!
    @IBOutlet weak var inviteDescLabel: UILabel!
    @IBOutlet weak var shareLinkButton: UIButton!
    @IBOutlet weak var emailTitleLabel: UILabel!
    
    @IBOutlet weak var terms_conditionBtn: UIButton!
    @IBOutlet weak var inviteButton: UIButton!
    
    var tokenValue: NSArray?
    var viewModel = SettingViewModel()
    let predicate = EmailValidationPredicate()
    var emailId: String?
    var parser: String?
    var loginData = [UserData]()

    override func viewDidLoad() {
        super.viewDidLoad()
        self.customUI()
        // Do any additional setup after loading the view.
    }
    
    func customUI() {
        self.loginData = [UserDefaultModule.shared.getLoginData()]
        self.view.addSubview(indicatorView)
        self.navigationController?.isNavigationBarHidden = false
        self.inviteTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: boldLargeFont, align: .left, text: "invite_friends")
        self.inviteDescLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .left, text: "invite_desc")
        
//        "invite_desc": "Invite your friends to join Ampersand: Rent & Share via email. You can invite your friends from social media by sharing the link or by email using the below option.",
//        "invite_desc": "Invitez vos amis à rejoindre Rbnb par email \nVous pouvez inviter leurs amis des médias sociaux en partageant le lien ou par courriel en utilisant l'option de ci-dessous","
        
        
        self.shareLinkButton.cornerMiniumRadius()
        self.shareLinkButton.backgroundColor = UIColor(named: "accent") ?? .white
        self.shareLinkButton.config(color: UIColor(named: "White") ?? .white, font: regular14, align: .center, title: "share_link")
        
        self.emailTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: UIFont(name: regularFontName, size: 25), align: .left, text: "email_invite")
        self.tokenView.delegate = self
        tokenView.promptText = ""
        self.tokenView.placeholder = Utility().language().value(forKey: "email_prompt") as? String ?? "email_prompt"
        self.tokenView.placeholderColor = UIColor(named: "primary_text") ?? .white
        self.tokenView.paddingX = 0
        self.tokenView.maxTokenLimit = -1
        self.tokenView.tokenizingCharacters = [" ",","]
        self.tokenView.shouldHideSearchResultsOnSelect = true
        self.tokenView.activityIndicatorColor = UIColor.gray
        self.tokenView.layer.borderColor = UIColor.clear.cgColor
        self.tokenView.backgroundColor = UIColor.clear
        self.tokenView.searchResultHeight = 0.0
        self.tokenView.maximumHeight = 100
        self.tokenView.style = .squared
        self.tokenView.placeholderColor = UIColor(named: "TabUnSelectedColor") ?? .white
        self.tokenView.font = regular14!
        
        self.inviteButton.cornerMiniumRadius()
        self.inviteButton.setBorder(color: UIColor(named: "accent") ?? .white)
        self.inviteButton.backgroundColor = UIColor(named: "White") ?? .white
        self.inviteButton.config(color: UIColor(named: "accent") ?? .white, font: regular14, align: .center, title: "invite")
        
        self.terms_conditionBtn.config(color: UIColor(named: "primary_text") ?? .white, font: regular14, align: .left, title: "terms")
        
        self.navigationController?.customRightBarButtonView(title: "setting", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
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
        self.navigationController?.isNavigationBarHidden = true
        self.terms_conditionBtn.isUserInteractionEnabled = true
        self.customUI()
    }
    
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    @IBAction func shareButtonAct(_ sender: UIButton) {
        if UserDefaultModule().getCurrentUserID() != nil {
        let text = self.loginData.first?.referal_url ?? ""
        let vc = UIActivityViewController(activityItems: [text], applicationActivities: [])
        
        if vc.popoverPresentationController != nil{
            popoverPresentationController?.sourceView = self.view
            popoverPresentationController?.sourceRect = self.view.bounds
        }
        self.present(vc, animated: true, completion: nil)
        }else{
            let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil) as SigninFrontPage
            vc.viewControllerType = "push"
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func inviteButtonAct(_ sender: UIButton) {
        if UserDefaultModule().getCurrentUserID() != nil {
            print("self.emailId:\(self.emailId ?? "")")
        if let emailId : String = self.emailId, emailId != "" {
        self.tokenView.resignFirstResponder()
        Utility().startAnimation(viewController: self)
        CallParsingFunction().getInviteFriendsData(user_id:  UserDefaultModule().getCurrentUserID()! as String, email_id: emailId, onSuccess: { (response) in
                let status:String = response.value(forKey: "status") as! String
                if status == "true" {
                    self.emailId = ""
                    //self.view.makeToast((Utility().language().value(forKey: "email_invite_sent") as? String ?? "Email invite sent successfully."))
                    let alert = UIAlertController(title: "", message: (Utility().language().value(forKey: "email_invite_sent") as? String ?? ""), preferredStyle: .alert)
                    let action = UIAlertAction(title: "OK", style: .default) { (UIAlertAction) in
                        self.tokenView.becomeFirstResponder()
                    }
                    alert.addAction(action)
                    self.present(alert, animated: true, completion: nil)
                    
                    self.tokenView.deleteAllTokens()
                    Utility().stopAnimation(viewController: self)
                }
            }) { (error) in
                Utility().stopAnimation(viewController: self)
            }
        } else {
            self.view.endEditing(true)
            self.view.makeToast(Utility().language().value(forKey: "email_error2") as? String ?? "")
            print("error")
            Utility().stopAnimation(viewController: self)
        }
        } else {
            let vc = SigninFrontPage(nibName: "SigninFrontPage", bundle: nil) as SigninFrontPage
            vc.viewControllerType = "push"
            self.navigationController?.pushViewController(vc, animated: true)
        }
    }
    
    @IBAction func TermsButtonAct(_ sender: UIButton) {
        sender.isUserInteractionEnabled = false
        self.viewModel.getAdminData(onSuccess: { (success) in
            let pageObj = TermsAndCoditionPage()
            pageObj.titleString = "terms"
            pageObj.termsString = (self.viewModel.adminData?.result.termsConditions.mainContent ?? "") + (self.viewModel.adminData?.result.termsConditions.subContent ?? "")
            self.navigationController?.pushViewController(pageObj, animated: true)
        }) { (failure) in
        }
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
extension InviteFriends: KSTokenViewDelegate {
    func tokenViewDidEndEditing(_ tokenView: KSTokenView) {
        if self.tokenView.tokens()?.count == 0{
            if self.tokenView.text != "" {
                self.tokenView.text = self.tokenView.text
                tokenView.addToken(KSToken(title: self.tokenView.text))
            }
        }
    }

    func tokenView(_ tokenView: KSTokenView, performSearchWithString string: String, completion: ((Array<AnyObject>) -> Void)?) {
    }
    func tokenView(_ tokenView: KSTokenView, displayTitleForObject object: AnyObject) -> String {
        return ""
    }
    func tokenView(_ tokenView: KSTokenView, willAddToken token: KSToken) {
        if self.tokenView.tokens()?.count == 0{
            self.emailId = nil
        }
    }
    
    func tokenView(_ tokenView: KSTokenView, didAddToken token: KSToken) {
        print("token \(token)")
        print("token_title \(token.title)")
        let key = token.title
        if self.predicate.evaluate(with: key){
            self.tokenView.activityIndicatorColor = UIColor(named: "accent") ?? .white
            print("predicate.evaluate")
            if self.emailId == nil {
                self.emailId = key
            }else{
                self.emailId?.append(",")
                self.emailId = (self.emailId! + key)
            }
            print(self.emailId!)
        }
        else{
            print("fail")
            self.tokenView.deleteLastToken()
        }
    }
    func tokenView(_ tokenView: KSTokenView, willDeleteToken token: KSToken) {
        print("token \(token)")
    }
    func tokenView(_ tokenView: KSTokenView, didDeleteToken token: KSToken) {
        let key:String = token.title
        let bfrcoma = (","+key)
        let aftComa = (key+",")
        
        print(bfrcoma)
        print(aftComa)
        
        if let range = self.emailId?.range(of: bfrcoma){
            self.emailId?.removeSubrange(range)
            print(key)
            print(self.emailId!)
        }else if let range = self.emailId?.range(of: aftComa){
            self.emailId?.removeSubrange(range)
            print(self.emailId!)
        }
        else if let range = self.emailId?.range(of: key){
            self.emailId?.removeSubrange(range)
        }
    }
}
