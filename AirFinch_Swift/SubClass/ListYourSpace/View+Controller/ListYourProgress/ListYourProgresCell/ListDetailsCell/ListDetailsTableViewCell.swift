import UIKit

protocol calenderPickerDelegate {
    func minMaxDayPickerAct(_ night_availabletime: String,ifChecking: Bool, time: String)
}
class ListDetailsTableViewCell: UITableViewCell {

    @IBOutlet weak var startDateLabel: UILabel!
    @IBOutlet weak var endDateLabel: UILabel!
    @IBOutlet weak var oneTimeView: UIView!
    @IBOutlet weak var startEndDateButton: UIButton!
    @IBOutlet weak var endTimeTitleLabel: UILabel!
    @IBOutlet weak var startTimeTitleLabel: UILabel!
    @IBOutlet weak var priceTextField: UITextField!
    @IBOutlet weak var collectionViewHeightConst: NSLayoutConstraint!
    @IBOutlet weak var collectionView: UICollectionView!
    @IBOutlet weak var slashImageView: UIImageView!
    @IBOutlet weak var oneTimeStackView: UIStackView!
    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var checkBoxButton: UIButton!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var titleLabel: UILabel!
    
    @IBOutlet weak var checkboxstack: UIStackView!
    @IBOutlet weak var checkBoxBTNforcancelation: UIButton!
    var isSelect = false
    var timerArr = [Availability]()
    var calenderStruct = CalenderModel()
    var addDetailVC: AddListDetailsViewController?
    var durationType = ""
    let pickerArr = [1,2,3,4,5,6,7,8,9,10,11,12,13,14,15,16,17,18,19,20,21,22,23,24]
    var nightlyAvailTime = ""
    var checkInTime = ""
    var checkOutTime = ""
    var delegate: calenderPickerDelegate?
    
    var priceTextFieldType = ""

    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    override func layoutIfNeeded() {
        
        if self.timerArr.count == 1 || self.timerArr.count == 2{
            self.collectionViewHeightConst.constant = 45
        }else if self.timerArr.count == 3 || self.timerArr.count == 4{
            self.collectionViewHeightConst.constant = 90
        }else if self.timerArr.count == 5 || self.timerArr.count == 6{
            self.collectionViewHeightConst.constant = 135
        }else if self.timerArr.count == 7 || self.timerArr.count == 8{
            self.collectionViewHeightConst.constant = 180
        }else if self.timerArr.count == 9 || self.timerArr.count == 10{
            self.collectionViewHeightConst.constant = 225
        }else if self.timerArr.count == 11 || self.timerArr.count == 12{
            self.collectionViewHeightConst.constant = 270
        }else if self.timerArr.count == 13 || self.timerArr.count == 14{
            self.collectionViewHeightConst.constant = 315
        }else{
            self.collectionViewHeightConst.constant = collectionView.contentSize.height + 0
        }
    }
    
    func configUI() {
        self.checkBoxBTNforcancelation.isHidden = true
        self.priceTextField.delegate = self
        self.priceTextField.isHidden = true
        self.collectionView.delegate = self
        self.collectionView.dataSource = self
        self.collectionView.isHidden = true
        self.oneTimeView.isHidden = true
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "photos")
        self.startTimeTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "start_date")
        self.endTimeTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "end_date")
        self.startDateLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "")
        self.endDateLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "")
        self.descLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regular14, align: .left, text: "photos")
        self.priceTextField.config(color: UIColor(named: "primary_text") ?? .white, align: .left, placeHolder: "1_hours", Font: regular14)
        self.checkBoxButton.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
        self.checkBoxBTNforcancelation.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
        self.collectionView.register(UINib(nibName: "StartEndTimeCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "StartEndTimeCollectionViewCell")
    }
    
    
    func loadData(title: String, desc: String) {
        self.collectionView.isHidden = true
        self.titleLabel.text = (Utility().language().value(forKey: title) as? String ?? "")
        self.descLabel.config(color: UIColor(named: "fifth_text") ?? .white, font: fontRegular13, align: .left, text: "photos")
        self.descLabel.text = desc
    }
    func loadAddDetailsData(title: String, desc: String) {
        self.collectionView.isHidden = true
        self.priceTextField.isHidden = true
        self.titleLabel.isHidden = false
        self.titleLabel.text = title
        self.descLabel.text = desc
    }
    func loadAddDetailsDataCP(title: String, desc: String) {
        self.checkBoxButton.isHidden = true
        self.checkBoxBTNforcancelation.isHidden = false
        self.checkBoxBTNforcancelation.setImage(#imageLiteral(resourceName: "blank_checkbox"), for: .normal)
        self.collectionView.isHidden = true
        self.priceTextField.isHidden = true
        self.titleLabel.isHidden = false
        self.titleLabel.text = title
        self.descLabel.text = desc
    }
    func loadMinMaxData(title: String, calender: CalenderModel, index: IndexPath, durationType: String,type:String? = "") {
        self.priceTextFieldType = type ?? ""
        self.calenderStruct = calender
        self.collectionView.isHidden = true
        self.descLabel.isHidden = true
        self.titleLabel.text = title
        self.priceTextField.tag = (index.section * 10) + index.row
        self.priceTextField.isHidden = false
        self.durationType = durationType

        if index.section == 1 {
            self.oneTimeView.isHidden = true
            self.checkBoxButton.isHidden = true
//            if durationType == "pernight" {
                if index.row == 0 {
                    if self.calenderStruct.minimum_stay != "0"  {
                        if self.calenderStruct.minimum_stay ?? "" == "1"{
                            self.priceTextField.text = "\(self.calenderStruct.minimum_stay ?? "") hour"
                        }else{
                            self.priceTextField.text = "\(self.calenderStruct.minimum_stay ?? "") hours"
                        }
                    }
                }
//                else if index.row == 1 {
//                    if self.calenderStruct.maximum_stay != "0" {
//                        self.priceTextField.text = self.calenderStruct.maximum_stay
//                    }
//                }
//            }
//            else{
//            }
        }
//        else if index.section == 2{
//            self.oneTimeView.isHidden = true
//            self.checkBoxButton.isHidden = true
//            let checkInOutTime = self.calenderStruct.night_availabletime.components(separatedBy: "-")
//            let datePickerView = UIPickerView()
//            datePickerView.delegate = self
//            self.priceTextField.inputView = datePickerView
//            if index.row == 0 {
//                self.priceTextField.text = checkInOutTime.first
//            }
//            else {
//                self.priceTextField.text = checkInOutTime.last?.trimmingCharacters(in: .whitespaces)
//            }
//            self.checkInTime = checkInOutTime.first ?? ""
//            self.checkOutTime = checkInOutTime.last ?? ""
//        }
    }
    func calenderDetailsView(title: String, desc: String, timeArray: [Availability]) {
        self.priceTextField.isHidden = false
        self.descLabel.isHidden = true
        
        //self.collectionView.isHidden = true //old
        self.checkBoxButton.setImage(#imageLiteral(resourceName: "plus"), for: .normal)
        self.titleLabel.isHidden = true
        
        self.timerArr = timeArray
        
        if timeArray.count > 0 {
            self.layoutIfNeeded()
            self.collectionView.isHidden = true
            self.timerArr = timeArray
            self.collectionView.reloadData()
        }
    }
    func loadFilterData(title: String) {
        self.collectionView.isHidden = true
        self.titleLabel.text = title.capitalized
        self.dividerView.isHidden = true
           self.descLabel.isHidden = true
        
       }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    
}
extension ListDetailsTableViewCell: UITextFieldDelegate {
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        let sec = self.priceTextField.tag / 10
        let row = self.priceTextField.tag % 10
        
        if sec == 1 {
            if row == 0 {
                // Add "hours" text after the user finishes editing
                if let text = textField.text, !text.isEmpty {
                    self.calenderStruct.minimum_stay = text
                    if text == "1" {
                        textField.text = "\(text)"
                    }else{
                        textField.text = "\(text)"

                    }
                }else{
                    self.calenderStruct.minimum_stay = textField.text!
                }
            } else {
                self.calenderStruct.maximum_stay = textField.text!
            }
        }
    }

    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        guard self.priceTextFieldType == "minimum_stay" else {
            return true
        }
        
        let currentText = textField.text ?? ""
        
        // Remove any " hour"/" hours" suffix to get the pure number
        var trimmedText = currentText
        if trimmedText.hasSuffix(" hours") {
            trimmedText = String(trimmedText.dropLast(6))
        } else if trimmedText.hasSuffix(" hour") {
            trimmedText = String(trimmedText.dropLast(5))
        }
        
        // Update the new text based on typing
        if let textRange = Range(range, in: trimmedText) {
            let updatedText = trimmedText.replacingCharacters(in: textRange, with: string)
            
            // Allow only numbers
            if updatedText.isEmpty {
                textField.text = ""
                return false
            }
            
            if let number = Int(updatedText) {
                if number == 1 {
                    textField.text = "1 hour"
                } else {
                    textField.text = "\(number) hours"
                }
                
                // Move cursor JUST BEFORE the space before "hour(s)"
                if let position = textField.position(from: textField.beginningOfDocument, offset: "\(number)".count) {
                    textField.selectedTextRange = textField.textRange(from: position, to: position)
                }
            } else {
                return false
            }
            
            return false
        }
        
        return true
    }





}
extension ListDetailsTableViewCell: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.timerArr.count
    }
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        return CGSize(width: (self.collectionView.bounds.width / 2 - 10), height: 40)
    }
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "StartEndTimeCollectionViewCell", for: indexPath) as! StartEndTimeCollectionViewCell
        var startTime = "0"
        var endTime = "0"
        
        if (self.timerArr[indexPath.row].startdate ?? 0) < 12 {
            if (self.timerArr[indexPath.row].startdate ?? 0) == 0 {
                startTime = "12 AM"
            }
            else {
                startTime = "\((self.timerArr[indexPath.row].startdate ?? 0)) AM"

            }
        }
        else {
            if (self.timerArr[indexPath.row].startdate ?? 0) == 12 {
                startTime = "12 PM"
            }
            else {
                startTime = "\((self.timerArr[indexPath.row].startdate ?? 0) - 12) PM"
            }
        }
        if (self.timerArr[indexPath.row].enddate ?? 0) < 12 {
            if (self.timerArr[indexPath.row].enddate ?? 0) == 0 {
                endTime = "12 AM"
            }
            else {
                endTime = "\((self.timerArr[indexPath.row].enddate ?? 0)) AM"
            }
        }
        else {
            if (self.timerArr[indexPath.row].enddate ?? 0) == 12 {
                endTime = "12 PM"
            }
            else {
                endTime = "\((self.timerArr[indexPath.row].enddate ?? 0) - 12) PM"
            }
        }
        cell.cancelButton.tag = indexPath.item
        cell.cancelButton.addTarget(self, action: #selector(self.cancelButtonAct(_:)), for: .touchUpInside)
        cell.timerLabel.text = startTime + " - " + endTime
        
        if self.timerArr.count == 1 || self.timerArr.count == 2{
            self.collectionViewHeightConst.constant = 45
        }else if self.timerArr.count == 3 || self.timerArr.count == 4{
            self.collectionViewHeightConst.constant = 90
        }else if self.timerArr.count == 5 || self.timerArr.count == 6{
            self.collectionViewHeightConst.constant = 135
        }else if self.timerArr.count == 7 || self.timerArr.count == 8{
            self.collectionViewHeightConst.constant = 180
        }else if self.timerArr.count == 9 || self.timerArr.count == 10{
            self.collectionViewHeightConst.constant = 225
        }else if self.timerArr.count == 11 || self.timerArr.count == 12{
            self.collectionViewHeightConst.constant = 270
        }else if self.timerArr.count == 13 || self.timerArr.count == 14{
            self.collectionViewHeightConst.constant = 315
        }else{
            self.collectionViewHeightConst.constant = collectionView.contentSize.height + 20
        }
        
//        self.collectionViewHeightConst.constant = (self.collectionView.collectionViewLayout.collectionViewContentSize.height + 20)
        
//        self.collectionViewHeightConst.constant = collectionView.contentSize.height + 20
        return cell
    }
    @objc func cancelButtonAct(_ sender: UIButton) {
        addDetailVC?.removeAct(sender.tag)
    }
}
extension ListDetailsTableViewCell: UIPickerViewDelegate, UIPickerViewDataSource {
    func numberOfComponents(in pickerView: UIPickerView) -> Int {
        return 1
    }

    func pickerView(_ pickerView: UIPickerView, numberOfRowsInComponent component: Int) -> Int {
        return pickerArr.count
    }
    func pickerView(_ pickerView: UIPickerView, titleForRow row: Int, forComponent component: Int) -> String? {
        return "\(pickerArr[row])"
    }
    func pickerView(_ pickerView: UIPickerView, didSelectRow row: Int, inComponent component: Int) {
//        let sec = self.priceTextField.tag / 10
        let rowVal = self.priceTextField.tag % 10

        if rowVal == 0 {
            self.checkOutTime = ""
            self.checkInTime = "\(self.pickerArr[row])"
            self.nightlyAvailTime = "\(self.pickerArr[row])" + " -"
            self.priceTextField.text = self.checkInTime
            delegate?.minMaxDayPickerAct(self.nightlyAvailTime, ifChecking: true, time: self.checkInTime)
        }
        else {
            self.checkOutTime = "\(self.pickerArr[row])"
            self.nightlyAvailTime = self.checkInTime + " - " + "\(self.pickerArr[row])"
            self.priceTextField.text = "\(self.pickerArr[row])"
            delegate?.minMaxDayPickerAct(self.nightlyAvailTime, ifChecking: false, time: self.checkOutTime)

        }
    }
}
extension calenderPickerDelegate {
    func minMaxDayPickerAct(_ night_availabletime: String,ifChecking: Bool, time: String)
    {
        
    }
}


