//
//  DetailListSubViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 19/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit

class DetailListSubViewController: UIViewController {
    
    @IBOutlet weak var tableView: UITableView!
    
    var type = ""
    var detailsModel: ViewDetailsModel?
    
    override func viewDidLoad() {
        super.viewDidLoad()
               // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        self.customUI()
    }
    override func viewWillDisappear(_ animated: Bool) {
    }
    
    func customUI() {
        print("self.type:\(self.type)")
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: "", fColor: "TitleColor", fontName: fontRegular18, imageName: "left_arrow_black", isLeft: true, vc: self, transparantView: false)

        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)

        self.navigationController?.isNavigationBarHidden = false
        self.view.addSubview(indicatorView)
        tableView.estimatedRowHeight = 50
        tableView.rowHeight = UITableView.automaticDimension
        self.tableView.register(UINib(nibName: "DetailListHeaderTableViewCell", bundle: nil), forCellReuseIdentifier: "DetailListHeaderTableViewCell")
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
    @IBAction func backButtonAct(_ sender: UIButton) {
        self.navigationController?.popViewController(animated: true)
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

extension DetailListSubViewController: UITableViewDelegate, UITableViewDataSource {
 
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        if self.type == "cancellation"{
            let headerView = UIView(frame: CGRect(x: 0, y: 0, width: tableView.frame.width, height: 90))
            headerView.backgroundColor = UIColor(named: "White") ?? .white

            // Title Label (Top)
            let titleLabel = UILabel(frame: CGRect(x: 10, y: 10, width: tableView.frame.width - 20, height: 30))
            titleLabel.font = semiBold22
            titleLabel.textColor = UIColor(named: "TitleColor")
            titleLabel.textAlignment = .left

            var titleStr = ""
            if type == "safety_features" {
                titleStr = (Utility().language().value(forKey: "amenities") as? String ?? "")
            } else {
                titleStr = (Utility().language().value(forKey: self.type) as? String ?? "")
            }
            titleLabel.text = titleStr

            // Image View (Below title)
            let imageView = UIImageView(frame: CGRect(x: 0, y: 50, width: self.view.frame.width, height: 100))
            imageView.image = UIImage(named: "Cans_img") // 🔄 Replace with your asset name
            imageView.contentMode = .scaleAspectFit

            // Add subviews
            headerView.addSubview(titleLabel)
            headerView.addSubview(imageView)

            return headerView
        }else{
            let headerView = UIView.init(frame: CGRect.init(x: 0, y: 0, width: tableView.frame.width, height: 50))
            headerView.backgroundColor = UIColor(named: "White") ?? .white
            let btn = UIButton()
            btn.frame = CGRect.init(x: 15, y: 0, width: tableView.frame.width - 30, height: 50)
            btn.titleLabel?.font = semiBold22
            btn.isUserInteractionEnabled = false
            btn.contentHorizontalAlignment = .leading
            btn.titleLabel?.textAlignment = .left
            btn.setTitleColor(UIColor(named: "TitleColor"), for: .normal)
            var titleStr = ""
            if type == "safety_features" {
                titleStr = (Utility().language().value(forKey: "amenities") as? String ?? "")
            }else {
                titleStr = (Utility().language().value(forKey: self.type) as? String ?? "")
            }
            
            btn.setTitle(titleStr, for: .normal)
            headerView.addSubview(btn)
            return headerView
        }
 
    }

    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        if self.type == "cancellation"{
            return 160
        }else{
            return 50
        }
    }
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        if type == "amenities" {
            return self.detailsModel?.result.amenities.count ?? 0
        }
        else if type == "safety_features" {
            return self.detailsModel?.result.safetyFeatures.count ?? 0
        }
        else {
            return 1
        }
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DetailListHeaderTableViewCell") as! DetailListHeaderTableViewCell
        if let res = self.detailsModel?.result {
            if type == "amenities" {
                cell.loadDetailSubDatas(title: res.amenities[indexPath.row].name, image: res.amenities[indexPath.row].image, isImageVisible: true)
            }
            else if type == "safety_features"{
                cell.dotView.isHidden = false
                cell.loadDetailSubDatas(title: res.safetyFeatures[indexPath.row].name, image: res.safetyFeatures[indexPath.row].image, isImageVisible: true)
            }
            else if type == "house_rules" {
                cell.loadDetailSubDatas(title: res.homeRules, image: "", isImageVisible: false)
            }
            else {
//                Cans_img
                    cell.loadDetailSubDatas(title: res.cancellationPolicy, image: "", isImageVisible: false)
            }
        }
        
        return cell
    }
    func scrollViewDidScroll(_ scrollView: UIScrollView) {
//        if scrollView == self.tableView {
//            let y = 60 - (scrollView.contentOffset.y + 60)
//            let height = min(max(y, 0), 80)
//            topViewHeightConst.constant = height
//            if topViewHeightConst.constant <= 5 {
//                self.topView.isHidden = true
//            }
//            else {
//                self.topView.isHidden = false
//            }
//        }
    }
    
}
