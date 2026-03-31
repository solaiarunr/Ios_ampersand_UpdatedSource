//
//  paymentDetailsPage.swift
//  AirFinch_Swift
//
//  Created by HTS-SERVICETEAM on 02/03/19.
//  Copyright © 2019 BTMani. All rights reserved.
//

import UIKit

class paymentDetailsPage: UIViewController, UITableViewDelegate, UITableViewDataSource {

    @IBOutlet weak var tableView: UITableView!
    @IBOutlet weak var orderLbl: UILabel!
    @IBOutlet weak var visibleView: UIView!
    
    @IBOutlet weak var visibleLbl: UILabel!
    var viewDetails: PayResult?
    var paymentArr = ["total_nights", "security_deposit", "service_fee","total"]
    override func viewDidLoad() {
        super.viewDidLoad()
        // Do any additional setup after loading the view.
    }

    override func viewWillAppear(_ animated: Bool) {
        self.configUI()
    }
    
    func configUI() {
        self.tableView.register(UINib(nibName: "DetailListHeaderTableViewCell", bundle: nil), forCellReuseIdentifier: "DetailListHeaderTableViewCell")
        self.tableView.reloadData()
        self.orderLbl.config(color: UIColor(named: "third_text") ?? .white, font: fontRegular12, align: .left, text: "")
//        self.orderLbl.text = "Order #\(self.viewDetails?.orderId ?? 0)"
        self.orderLbl.text = "Booking ID: \(self.viewDetails?.reference_id ?? "0")"
        if self.viewDetails?.orderId ?? 0 == 0 {
            self.orderLbl.isHidden = true
        }else {
            if "\(self.viewDetails?.hostId ?? "")" != "\((UserDefaultModule().getCurrentUserID() ?? ""))" {
                self.orderLbl.isHidden = false
            }else {
                self.orderLbl.isHidden = false
            }
           
        }
        self.visibleView.cornerViewMiniumRadius()
        self.visibleView.backgroundColor = UIColor(named: "accent")
        self.visibleLbl.config(color: UIColor.white, font: fontRegular12, align: .left, text: "")
//        self.visibleLbl.config(color: UIColor(named: "gray_color") ?? .white, font: fontRegular12, align: .left, text: "")
    }
    
    @IBAction func colseButtonAct(_ sender: UIButton) {
        self.dismiss(animated: true, completion: nil)
    }
    
    func numberOfSections(in tableView: UITableView) -> Int {
        return 1
    }
    
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
        return paymentArr.count
    }
    func tableView(_ tableView: UITableView, heightForHeaderInSection section: Int) -> CGFloat {
        return 50
    }
    func tableView(_ tableView: UITableView, viewForHeaderInSection section: Int) -> UIView? {
        let headerView = UIView.init(frame: CGRect.init(x: 0, y: 0, width: tableView.frame.width, height: 50))
        headerView.backgroundColor = UIColor(named: "White") ?? .white
        let btn = UIButton()
        btn.frame = CGRect.init(x: 15, y: 0, width: tableView.frame.width - 30, height: 50)
        btn.titleLabel?.font = semiBold22
        btn.isUserInteractionEnabled = false
        btn.contentHorizontalAlignment = .leading
        btn.titleLabel?.textAlignment = .left
        btn.setTitleColor(UIColor(named: "TitleColor"), for: .normal)
        let titleStr = (Utility().language().value(forKey: "payment") as? String ?? "")
        btn.setTitle(titleStr, for: .normal)
        headerView.addSubview(btn)
        return headerView
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell = tableView.dequeueReusableCell(withIdentifier: "DetailListHeaderTableViewCell") as! DetailListHeaderTableViewCell
        if let viewData = self.viewDetails {
            
            cell.loadPaymentView(index: indexPath.row, viewData: viewData, title: self.paymentArr[indexPath.row])
            
            if indexPath.row == 2 {
                cell.titleLabel.isUserInteractionEnabled = true
                
                let imageAttachment = NSTextAttachment()
                imageAttachment.image = UIImage(named:"option_image")
                let imageOffsetY: CGFloat = -5.0
                imageAttachment.bounds = CGRect(x: 0, y: imageOffsetY, width: imageAttachment.image!.size.width, height: imageAttachment.image!.size.height)
                let attachmentString = NSAttributedString(attachment: imageAttachment)
                let completeText = NSMutableAttributedString(string: "")
                let myString = Utility().language().value(forKey: "service_fee") as? String ?? ""
                let attributedString: NSMutableAttributedString = NSMutableAttributedString(string: myString)
            
                attributedString.setColorForText(textForAttribute: "(Optional)", withColor: UIColor(named: "gray_color")!)
                
                completeText.append(attributedString)
                completeText.append(attachmentString)
                
                cell.titleLabel.attributedText = completeText
                cell.titleLabel.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.tapLabel(gesture:))))
               
            }
            else {
                cell.titleLabel.isUserInteractionEnabled = false
            }
        }
        return cell
    }
    
    @objc func tapLabel(gesture: UITapGestureRecognizer) {
        self.visibleLbl.text = "The service fee helps us cover the cost of running our platform and providing services related to your rental booking. For more information visit our FAQs."
        
//        self.visibleView.layer.borderWidth = 0.3
//        self.visibleView.layer.borderColor = UIColor.lightGray.cgColor
            if self.visibleView.isHidden {
                self.visibleView.isHidden = false
            }else {
                self.visibleView.isHidden = true
            }
        
    }
//    func shadowForView() {
//        visibleView.layer.masksToBounds = false
//        visibleView.layer.shadowColor = UIColor.black.cgColor
//        visibleView.layer.shadowOpacity = 0.2
//        visibleView.layer.shadowOffset = .zero
//        visibleView.layer.shadowRadius = 1
//        visibleView.layer.shouldRasterize = true
//    }

    @objc func backBtnTapped(_ sender:UIButton){
        self.navigationController?.dismiss(animated: true, completion: nil)
    }
}
