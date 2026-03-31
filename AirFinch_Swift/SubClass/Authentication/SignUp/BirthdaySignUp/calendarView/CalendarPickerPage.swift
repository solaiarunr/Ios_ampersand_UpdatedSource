//
//  CalendarPickerPage.swift
//  AirFinch_Swift
//
//  Created by HTS-SERVICETEAM on 18/01/19.
//  Copyright © 2019 BTMani. All rights reserved.
//

import UIKit

class CalendarPickerPage: UIViewController {

    @IBOutlet weak var titleLbl: UILabel!
    @IBOutlet weak var datePicker: UIDatePicker!
    @IBOutlet weak var cancelBtn: UIButton!
    @IBOutlet weak var okBtn: UIButton!
    
    var tempDateText = UITextField()
    var date = String()
    var delegare = UIApplication.shared.delegate as! AppDelegate
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.datePicker.datePickerMode = .date
        if #available(iOS 13.4, *) {
            self.datePicker.preferredDatePickerStyle = .wheels
        } else {
            // Fallback on earlier versions
        }
        tempDateText.inputView = self.datePicker
       //self.datePicker.date = Calendar.current.date(byAdding: .year, value: -18, to: Date())!
        self.datePicker.date = Utility.calendar.date(byAdding: .year, value: -18, to: Date())!
        self.datePicker.addTarget(self, action: #selector(datepickerChanged(datePicker:)), for: .valueChanged)
        
        self.okBtn.setTitle("Okay", for: .normal)
        self.okBtn.setTitleColor(UIColor.orange, for: .normal)
        
        self.cancelBtn.setTitle("Cancel", for: .normal)
        self.cancelBtn.setTitleColor(UIColor.black, for: .normal)
        
        
        // Do any additional setup after loading the view.
    }


    /*
    // MARK: - Navigation

    // In a storyboard-based application, you will often want to do a little preparation before navigation
    override func prepare(for segue: UIStoryboardSegue, sender: Any?) {
        // Get the new view controller using segue.destination.
        // Pass the selected object to the new view controller.
    }
    */
    
    @objc func datepickerChanged(datePicker: UIDatePicker){
        
        let dateFormatter = DateFormatter()
        dateFormatter.dateFormat = "MM/dd/yyyy"
        
        print(self.datePicker.date)
        self.tempDateText.text = dateFormatter.string(from: self.datePicker.date)
        self.date = "\(dateFormatter.string(from: self.datePicker.date))"
//        self.view.endEditing(true)
        
    }
    @IBAction func okayBtnTapped(_ sender: Any) {
        self.delegare.tempDetailsDict.setValue("\(self.date)", forKey: "birthday")
        self.navigationController?.dismiss(animated: true, completion: nil)
    }
    
    @IBAction func cancelBtnTapped(_ sender: Any) {
        self.navigationController?.dismiss(animated: true, completion: nil)
    }
    

}
