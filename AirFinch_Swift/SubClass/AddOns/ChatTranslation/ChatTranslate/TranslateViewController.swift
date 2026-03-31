//
//  TranslateViewController.swift
//  Joysale_Swift
//
//  Created by Arun Andiselvam on 12/5/20.
//  Copyright © 2020 Hitasoft. All rights reserved.
//

import UIKit

class TranslateViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    var translateArray = [Language]()
    open var refreshPage: ((_ page: Bool) -> ())?
    let language : NSDictionary = Utility().language()

    override func viewDidLoad() {
        super.viewDidLoad()
        self.view.addSubview(indicatorView)
         self.configUI()
        // Do any additional setup after loading the view.
    }
   
    func configUI() {
        
        self.navigationController?.isNavigationBarHidden = false
//        self.navigationController?.customRightBarButtonView(title: "\(self.language.value(forKey: "Change Chat Language")!)", fColor: "TitleColor", fontName: fontRegular16, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: "\(self.language.value(forKey: "Change Chat Language")!)", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)
        

        self.tableView.register(UINib(nibName: "TranslateTableViewCell", bundle: nil), forCellReuseIdentifier: "TranslateTableViewCell")
        self.getSupportedLanguages()
    }
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false
 
    }
    override func viewDidAppear(_ animated: Bool) {
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
    }
    override func viewDidDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
    }
    
    override var preferredStatusBarStyle: UIStatusBarStyle {
        return .lightContent
    }
    override func viewWillDisappear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = false

    }
    func getSupportedLanguages(){
        Utility.shared.startAnimation(viewController: self)
        SwiftGoogleTranslate.shared.start(with: GOOGLE_API_KEY)
        SwiftGoogleTranslate.shared.languages { (languages, error) in
            if let languages = languages {
                DispatchQueue.main.async {
                    self.translateArray = languages
                    print("call tranlate \(languages)")
                    self.tableView.reloadData()
                }
            }else{
                print("error tranlate \(String(describing: error?.localizedDescription))")
            }
            Utility.shared.stopAnimation(viewController: self)
        }
    }
    @objc func barButtonAction(_ notification: Notification) {
        print(notification)
        if let isLeft = notification.userInfo?["isLeft"] as? Int {
            print(isLeft)
            if isLeft == 0 {
                self.refreshPage?(false)
                self.navigationController?.popViewController(animated: true)
            }
        }
    }

    
}
extension TranslateViewController : UITableViewDelegate, UITableViewDataSource{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if section == 0 {
            return 1
        }
        return translateArray.count
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return 50
    }
    func numberOfSections(in tableView: UITableView) -> Int {
        return 2
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "TranslateTableViewCell") as! TranslateTableViewCell
        cell.tickicon.image = #imageLiteral(resourceName: "blank_checkbox")
        cell.selectionStyle = .none
        if indexPath.section == 0 {
            cell.LanguageLabel.text = "None"
            if SwiftGoogleTranslate.shared.selectdLanguage.language.lowercased() == "none"  || SwiftGoogleTranslate.shared.selectdLanguage.language.lowercased() == ""
            {
                cell.tickicon.image = #imageLiteral(resourceName: "accent_check_box")
            }
        }
        else {
            cell.loadData(self.translateArray[indexPath.row])
            if SwiftGoogleTranslate.shared.selectdLanguage.language.lowercased() == self.translateArray[indexPath.row].language.lowercased() {
                cell.tickicon.image = #imageLiteral(resourceName: "accent_check_box")
            }
        }
         return cell
    }
    
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        if indexPath.section == 0 {
            SwiftGoogleTranslate.shared.selectdLanguage = Language(language: "none", name: "none")
            print(SwiftGoogleTranslate.shared.selectdLanguage)
        }
        else {
            SwiftGoogleTranslate.shared.selectdLanguage = self.translateArray[indexPath.row]
        }
        self.refreshPage?(true)
        self.tableView.reloadData()
        DispatchQueue.main.async {
            self.navigationController?.popViewController(animated: true)
        }
    }
}
