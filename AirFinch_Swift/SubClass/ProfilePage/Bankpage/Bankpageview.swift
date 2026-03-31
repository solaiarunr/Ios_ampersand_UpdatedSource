//
//  Bankpageview.swift
//  AirFinch_Swift
//
//  Created by HTS-SonomaAir on 15/10/24.
//  Copyright © 2024 BTMani. All rights reserved.
//

import UIKit
protocol CellDelegate: AnyObject {
    func didTapButtonInCell()
}

class Bankpageview: UIViewController {
   
    let countryArray = ["GCash","PayMaya","Banco De Oro Unibank, Inc.","Bank of the Philippine Islands (BPI)","Metropolitan Bank and Trust Company (Metrobank)"]
    let countryCodeArray = ["PH_GCASH","PH_PAYMAYA","PH_BDO","PH_BPI","PH_MET"]
    var data = ""
    weak var delegate: CellDelegate?
    @IBOutlet weak var tableviewHeight: NSLayoutConstraint!
    @IBOutlet weak var banktableview: UITableView!
    @IBOutlet weak var BackgroundView: UIView!
    @IBOutlet weak var TopView: UIView!
    @IBOutlet weak var TopLbl: UILabel!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.tableviewHeight.constant = CGFloat((50 * countryArray.count))
        self.banktableview.register(UITableViewCell.self, forCellReuseIdentifier: "cell")
        self.banktableview.dataSource = self
        self.banktableview.delegate = self
        self.TopLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: largeFont, align: .center, text: "Select Bank")

//        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap(_:)))
//            tapGesture.numberOfTapsRequired = 1
//        self.BackgroundView.addGestureRecognizer(tapGesture)
        self.BackgroundView.isUserInteractionEnabled = true
        self.TopView.roundTopCorners(radius: 10)
    }
    
//    @objc func handleTap(_ sender: UITapGestureRecognizer) {
//       // tapaction
//        let location = sender.location(in: self.BackgroundView)
//        if !banktableview.frame.contains(location) {
//            self.dismiss(animated: true)
//            }
//    }
    func callAPI(bankcode: String){
        var param = Parameters()
        param["bank_code"] = bankcode
        CallParsingFunction().editProfileData(param: param, onSuccess: { (response) in
            print(response)
            self.delegate?.didTapButtonInCell()
            self.dismiss(animated: true)
        }) { (error) in

        }
    }
   
    @IBAction func backgroundbtn(_ sender: Any) {
        self.dismiss(animated: true)
    }
    
}
extension Bankpageview: UITableViewDataSource,UITableViewDelegate{
    func tableView(_ tableView: UITableView, numberOfRowsInSection section: Int) -> Int {
         return countryArray.count
    }
    
    func tableView(_ tableView: UITableView, cellForRowAt indexPath: IndexPath) -> UITableViewCell {
        let cell:UITableViewCell = self.banktableview.dequeueReusableCell(withIdentifier: "cell") as UITableViewCell!
        cell.textLabel?.text = countryArray[indexPath.row]
        cell.textLabel?.numberOfLines = 0
        return cell
    }
    func tableView(_ tableView: UITableView, didSelectRowAt indexPath: IndexPath) {
        let selectedCountry = countryArray[indexPath.row]
        let selectedCountryCode = countryCodeArray[indexPath.row]
        print("Selected Country: \(selectedCountry) Selected Country Code: \(selectedCountryCode)")
        self.callAPI(bankcode: selectedCountryCode)
    }
    func tableView(_ tableView: UITableView, heightForRowAt indexPath: IndexPath) -> CGFloat {
        return UITableView.automaticDimension
    }
}
