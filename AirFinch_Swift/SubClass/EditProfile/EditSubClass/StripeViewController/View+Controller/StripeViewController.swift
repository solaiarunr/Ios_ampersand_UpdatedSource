//
//  StripeViewController.swift
//  Meetdoc
//
//  Created by Hitasoft on 21/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import SwiftyJSON
import AVFoundation
import WebKit

class StripeViewController: UIViewController {
    
    @IBOutlet weak var activityBgView: UIView!
    @IBOutlet weak var activityControlView: UIActivityIndicatorView!
    @IBOutlet weak var contentView: WKWebView!

    let appDelegate = UIApplication.shared.delegate as! AppDelegate
    var viewModel = SettingViewModel()
    var PayModel = ReviewAndPayViewModel()
    var stripe_url = ""
    var start_date = ""
    var end_date = ""
    var booking_time = ""
    var id = ""
    var token = ""
    var type = ""
    var list_id = ""
    var isFromList = false
    
    let child = SpinnerViewController()


    override func viewDidLoad() {
        super.viewDidLoad()
//        self.loaddata1()
//        self.loadData()
        makeUILoader()
        configUI()
        
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.setNavigationBarHidden(false, animated: false)

        
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: "", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)

        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        
    }
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .default
    }
    func loaddata1(){
        let callParsObj = CallParsingFunction()
        callParsObj.getAdminData(onSuccess: {response in
            print(response)
            let status: String = response.value(forKey: "status") as! String
            if status == "true"{
                let result: NSDictionary = response.value(forKey: "result") as! NSDictionary
                self.stripe_url = result.value(forKey: "connect_url") as! String
                self.configUI()
            }
        }, onFailure: {errorResponse in
            print(errorResponse ?? "Error")
            })
    }
    
    func loadData() {
        
        self.contentView.isHidden = false
        Utility().startAnimation(viewController: self)
        self.viewModel.addHostAccount(user_id: (UserDefaultModule().getCurrentUserID() ?? "") as String, code: "", onSuccess: { (success) in
            print(success)

        }) { (failure) in
            
            Utility().stopAnimation(viewController: self)
        }
        
    }
    func makeUILoader(){
        activityBgView.layer.cornerRadius = 12
        activityBgView.isHidden = true
        activityControlView.isHidden = true
        
    }
    func configUI() {
        contentView.isOpaque = false
        self.contentView.backgroundColor = UIColor(named: "White") ?? .white
        self.contentView.scrollView.backgroundColor = UIColor(named: "White") ?? .white
        self.contentView.navigationDelegate = self

        // Stripe
        let request = URLRequest(url: URL.init(string: stripe_url)!)
        print("stripe_url: \(stripe_url)")
        self.contentView.load(request)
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
    func createPayment() {
        activityControlView.isHidden = false
        activityBgView.isHidden = false
//        Utility().startAnimation(viewController: self)
        self.PayModel.ReserveData(user_id: (UserDefaultModule().getCurrentUserID() as String? ?? ""), list_id: self.list_id, type: self.type, start_date: self.start_date, end_date: self.end_date, booking_timing: self.booking_time,id: self.id , paytoken: token, onSuccess: { [self] (success) in
//            self.navigationController?.popViewController(animated: true)
//            var title = ""
//            if self.viewModel.settingData?.result ?? "" == "Order placed successfully." {
//                title = (Utility().language().value(forKey: "order_placed_successfully") as? String ?? "")
//            }
//            else {
//                title = self.viewModel.settingData?.result ?? ""
//            }
            activityControlView.isHidden = true
            activityBgView.isHidden = true
            let msg = (Utility().language().value(forKey: "order_placed_successfully") as? String ?? "Order Placed Successfully")
            let alertController = UIAlertController(title: "Booking successful!", message: msg, preferredStyle: .alert)
            let okButton = UIAlertAction(title: "OK", style: .default){
                (action) in
                let appDelegate = UIApplication.shared.delegate as! AppDelegate
                appDelegate.addingElementsToObjects()
                appDelegate.settingRootViewControllerFunction(2)
            }
            alertController.addAction(okButton)
            self.present(alertController, animated: true, completion: nil)
            
        }, onFailure: { [self] (failure) in
            activityControlView.isHidden = true
            activityBgView.isHidden = true
            self.navigationController?.popViewController(animated: true)
        })
    }
}
extension StripeViewController: WKNavigationDelegate {
    //MARK: WebKit navigation delegate
    func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {
        print("ERROR LOADING \(error.localizedDescription)")
    }
    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
        
        let Web_url = webView.url?.absoluteString ?? ""
        print("Web_url didFinish : \(Web_url)")
        //activityIndicator.stopAnimating()
//        activityIndicator.isHidden = true
        if !(Web_url.contains("code=success")) {
            activityControlView.isHidden = true
            activityBgView.isHidden = true
        }
        
//        Utility().stopAnimation(viewController: self)
    }
 
    
    func webView(_ webView: WKWebView, didStartProvisionalNavigation navigation: WKNavigation!) {
        
//        activityIndicator.isHidden = false
//        activityIndicator.startAnimating()
        
        activityControlView.isHidden = false
        activityBgView.isHidden = false
        
        let urlStr = webView.url?.absoluteString ?? ""
        print("webstripeurl: \(urlStr)")
        
            
            if (urlStr.contains("code=success")) {
                DispatchQueue.main.async {
                    webView.isUserInteractionEnabled = false
                    print("successfully created")
                    self.createPayment()
                }
            
        }
    }
}
