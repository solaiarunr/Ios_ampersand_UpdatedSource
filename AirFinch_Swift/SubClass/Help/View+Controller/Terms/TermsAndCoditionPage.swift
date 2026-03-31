//
//  TermsAndCoditionPage.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 08/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import WebKit

class TermsAndCoditionPage: UIViewController {

    @IBOutlet weak var backBtn: UIButton!
    
    @IBOutlet weak var HelpLbl: UILabel!
    @IBOutlet weak var webView: WKWebView!
    
    @IBOutlet weak var lineView: UIView!
    var termsString = ""
    var titleString = ""
var isfrom = ""
    override func viewDidLoad() {
        super.viewDidLoad()
        let htmlString:String = "<font face=\(WebViewFont) size='10'>\(termsString)"
        if let translated = Utility().language().value(forKey: self.titleString) as? String, !translated.isEmpty {
            self.HelpLbl.text = translated
        } else {
            self.HelpLbl.text = self.titleString
        }

        webView.loadHTMLString(htmlString, baseURL: nil)
        self.navigationController?.navigationBar.tintColor = UIColor(named: "White")
        self.navigationController?.navigationBar.tintColor = UIColor(named: "White")
        self.navigationController?.navigationBar.isTranslucent = true
        // Do any additional setup after loading the view.
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return UIStatusBarStyle.default
    }
    override func viewDidAppear(_ animated: Bool) {
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: Utility().language().value(forKey: titleString) as? String ?? "", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)

        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        if isfrom == "single"{
            self.HelpLbl.isHidden = true
            self.backBtn.isHidden = true
            self.lineView.isHidden  =  true
        }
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
    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    
    
    
    @IBAction func backBtnTap(_ sender: Any) {
        self.navigationController?.popViewController(animated:  true)
    }
    
}
