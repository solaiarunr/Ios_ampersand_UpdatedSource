
import UIKit
import DropDown
import GoogleMaps
import GooglePlaces
//import GooglePlacePicker

class AddDetailsTableViewCell: UITableViewCell {

    @IBOutlet weak var textFieldStackView: UIStackView!
    @IBOutlet weak var downArrowButton: UIButton!
    @IBOutlet weak var titleLabel: UILabel!
    @IBOutlet weak var descLabel: UILabel!
    @IBOutlet weak var symbol_lbl: UILabel!
    @IBOutlet weak var Currency_lbl: UILabel!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var textView: UITextView!
    @IBOutlet weak var textviewHeightConst: NSLayoutConstraint!

    var addDetailVC: AddListDetailsViewController?
    var countryModel = CountryResultModel()
    var isViewtype = ""
    var index = 0
    let dropDown = DropDown()
    var currentCurrency: CurrencyModel?
    var basePrice = ""
    var fetcher: GMSAutocompleteFetcher?
    var placesClient: GMSPlacesClient!
    var SelectedCoordination = CLLocationCoordinate2D()
    var locationArray = NSMutableArray()
    var result: AdminResultModel?
    var listViewModel = ListViewModel()
    var priceValArr = PriceModel()
    var durationType = ""
    var refreshData: (() -> Void)?

    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.textView.delegate = self
        self.titleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "video_url")
        self.descLabel.config(color: UIColor(named: "accent") ?? .white, font: regularFont, align: .left, text: "")
        self.textField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "", Font: regularFont)
    }
    func loadListDetails(title: String, viewType: String, index: Int) {
        self.textField.delegate = self
        self.descLabel.isHidden = true
        self.downArrowButton.isHidden = true
        self.titleLabel.text = (Utility().language().value(forKey: title) as? String ?? "")
        if viewType == "booking" {
            self.titleLabel.text = (Utility().language().value(forKey: title) as? String ?? "") + " " + (Utility().language().value(forKey: "optional") as? String ?? "")
        }

        self.isViewtype = viewType
        self.index = index
    }
    func loadPriceDetails(title: String, viewType: String, index: Int,result: AdminResultModel?,currency: CurrencyModel?, basePrice: String, viewResult: PriceModel, durationType: String) {
        self.priceValArr = viewResult
        self.isViewtype = viewType
        self.textField.delegate = self
        self.index = index
        self.descLabel.isHidden = true
        self.downArrowButton.isHidden = true
        self.titleLabel.text = (Utility().language().value(forKey: title) as? String ?? "")
        self.basePrice = basePrice
        self.currentCurrency = currency
        self.textField.isUserInteractionEnabled = true
        self.durationType = durationType
        self.Currency_lbl.text = currentCurrency?.symbol
        if index == 2 {
            if viewResult.security_deposit == "" || viewResult.security_deposit == "0"{
                self.textField.text = ""
                self.Currency_lbl.isHidden = true
            }else{
                self.Currency_lbl.isHidden = false
                self.symbol_lbl.text = currentCurrency?.symbol
                self.textField.text = viewResult.security_deposit
            }
            self.textField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "optional", Font: regularFont)
           
        }else if index == 1 {
            
            //Minimum Rental Price
            if viewResult.minimum_rental == "" || viewResult.minimum_rental == "0" {
                self.textField.text = ""
                self.Currency_lbl.isHidden = true
            }else{
                self.Currency_lbl.isHidden = false
                self.symbol_lbl.text = currentCurrency?.symbol
                self.textField.text = viewResult.minimum_rental
            }
            self.textField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "", Font: regularFont)
            self.textField.placeholder = "(\(currentCurrency?.symbol ?? "")\(viewResult.admin_minimum_rental_price ?? "") \(Utility().language().value(forKey: "minimum") as? String ?? ""))"

        }else{
            if viewResult.price == ""{
                self.textField.text = ""
                self.Currency_lbl.isHidden = true
            }else{
                self.Currency_lbl.isHidden = false
                self.symbol_lbl.text = currentCurrency?.symbol
                self.textField.text = viewResult.price
            }
            self.textField.placeholder = currentCurrency?.symbol
        }
    }
    func loadAddressDetails(title: String, viewType: String, index: Int,result: AdminResultModel, viewResult: CountryResultModel?, timeZoneArr: [TimeZoneModel]) {
        self.isViewtype = viewType
        self.textField.delegate = self
        self.index = index
        self.titleLabel.text = (Utility().language().value(forKey: title) as? String ?? "")
        self.result = result
        self.textField.isUserInteractionEnabled = true
        self.downArrowButton.isHidden = true
        if let viewRes = viewResult {
            self.countryModel = viewRes
            self.downArrowButton.isHidden = true
            if index == 0 {
                fetcher = GMSAutocompleteFetcher.init()
                fetcher?.delegate = self
                self.fetcher?.autocompleteFilter?.type = .city
                self.textField.text = viewRes.city + "," + viewRes.state + "," + viewRes.countryName
            }
            else if index == 2 {
                self.textField.text = viewRes.streetAddress
            }
            else if index == 3 {
                self.textField.text = viewRes.aptAddress
            }
            else if index == 7 {
                self.textField.text = viewRes.zipcode
            }
            else {
                self.textField.isUserInteractionEnabled = false
                if index == 1 {
                    self.textField.text = viewRes.timeZone
                }
                else if index == 4 {
                    self.textField.text = viewRes.city
                }
                else if index == 5 {
                    self.textField.text = viewRes.state
                }
                else if index == 6 {
                    self.textField.text = viewRes.countryName
                }
            }
        }
        if index == 1 {
            self.downArrowButton.isHidden = false
            self.timeZoneDropDownView(timeZone: timeZoneArr)
        }
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
    func configDropDownView(result: AdminResultModel) {
        dropDown.anchorView = self.textField
        dropDown.hide()
        dropDown.dataSource = result.currency.map({$0.code})
        dropDown.bottomOffset = CGPoint(x: 0, y:(dropDown.anchorView?.plainView.bounds.height)!)
        dropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            self.textField.text = item
            self.currentCurrency = result.currency[index]
            self.priceValArr.currency_id = "\(result.currency[index].id ?? 0)"
            self.addDetailVC?.updateCurrencyStatus(currency: self.currentCurrency, price: self.priceValArr)
            // Will set a custom width instead of the anchor view width
            self.dropDown.width = self.textField.frame.width
        }
    }
    
    func timeZoneDropDownView(timeZone: [TimeZoneModel]) {
        dropDown.hide()
        dropDown.dataSource = timeZone.map({$0.zone})
        dropDown.anchorView = self.textField
        self.textField.text = timeZone.first?.zone
        self.countryModel.timeZone = timeZone.first?.zone ?? ""
        self.countryModel.timezoneId = timeZone.first?.id ?? 0
        self.addDetailVC?.updateCountryStatus(countryVal: self.countryModel, index: index)
        dropDown.bottomOffset = CGPoint(x: 0, y:(dropDown.anchorView?.plainView.bounds.height)!)
        dropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            self.textField.text = item
            self.countryModel.timeZone = item
            self.countryModel.timezoneId = timeZone[index].id
            // Will set a custom width instead of the anchor view width
            self.dropDown.width = self.textField.frame.width
            self.addDetailVC?.updateCountryStatus(countryVal: self.countryModel, index: index)
        }
    }
}

//MARK: Location auto complete fetcher
extension AddDetailsTableViewCell: GMSAutocompleteFetcherDelegate, UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        self.dropDown.hide()
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if isViewtype == "price" {
            if index == 0 {
               self.priceValArr.price = self.textField.text!
            }
            else if index == 2 {
                self.priceValArr.security_deposit = self.textField.text!
            }else if index == 1{
                //Minimum rental price
                self.priceValArr.minimum_rental = self.textField.text!
            }
            self.addDetailVC?.updateValues(price: self.priceValArr)
        }
        else {
            if index == 2 {
                self.countryModel.streetAddress = textField.text!
            }
            else if index == 3 {
                self.countryModel.aptAddress = textField.text!
            }
            else if index == 7 {
                self.countryModel.zipcode = textField.text!
            }
            self.addDetailVC?.updateCountryStatus(countryVal: self.countryModel, index: index)

        }
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if isViewtype == "price"{
            let currentText = textField.text ?? ""
            guard let stringRange = Range(range, in: currentText) else { return false }
            let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
            self.Currency_lbl.isHidden = updatedText.isEmpty == true ? true : false
        }
        if isViewtype == "title"  {
            let currentText = textField.text ?? ""
            guard let stringRange = Range(range, in: currentText) else { return false }
            let updatedText = currentText.replacingCharacters(in: stringRange, with: string)
            return updatedText.count <= 50
        }
        if isViewtype == "address" && index == 0 {
            fetcher?.sourceTextHasChanged(textField.text!+string)
        }
        return true
    }
    func configLocationDropDownView() {
        dropDown.anchorView = self.textField // UIView or UIBarButtonItem
        dropDown.bottomOffset = CGPoint(x: 0, y:(dropDown.anchorView?.plainView.bounds.height)!)
        dropDown.width = self.textField.frame.width
        let countryVal = self.locationArray
        var countryArray = [String]()
        for country in self.locationArray {
            let countryDict = country as! Dictionary<String, Any>
            countryArray.append(countryDict["address_full"] as? String ?? "")
            
        }
        // The list of items to display. Can be changed dynamically
        dropDown.dataSource = countryArray
        dropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            self.textField.text = item
            let countryDict = self.locationArray[index] as! Dictionary<String, Any>
            self.getPlaceDetails(countryDict["placeID"] as? String ?? "")
            print("Selected item: \(item) at index: \(index)")
        }
    }
    func didFailAutocompleteWithError(_ error: Error) {
        print("Did Fail Auto Complete With Error :\(error.localizedDescription)")
        
    }
    
    func didAutocomplete(with predictions: [GMSAutocompletePrediction]) {
        self.locationArray.removeAllObjects()
        for prediction in predictions{
            let mutableDict = NSMutableDictionary()
            print("prediction value in predictions : \(prediction)")
            mutableDict.setValue(prediction.attributedPrimaryText.string, forKey: "address_first")
            mutableDict.setValue(prediction.attributedSecondaryText?.string, forKey: "address_second")
            mutableDict.setValue(prediction.placeID, forKey: "placeID")
            mutableDict.setValue(prediction.attributedFullText.string, forKey: "address_full")
            self.locationArray.addObjects(from: [mutableDict])
        }
        if self.locationArray.count == 0
        {
            self.dropDown.hide()
        }
        else
        {
            configLocationDropDownView()
            if self.dropDown.isHidden {
                self.dropDown.show()
            }
        }
    }
    
    func getPlaceDetails(_ placeID: String) {
        let placeClient = GMSPlacesClient.shared()
        placeClient.lookUpPlaceID(placeID) { (fields, error) in
             if let error = error {
               print("An error occurred: \(error.localizedDescription)")
               return
             }
             if let place = fields {
               print("The selected place is: \(place.name)")
                self.SelectedCoordination = place.coordinate
                self.setAddress(coordinate: self.SelectedCoordination)
             }
        }
    }
    func setAddress(coordinate:CLLocationCoordinate2D) {
        let geocoder = GMSGeocoder()
        geocoder.reverseGeocodeCoordinate(coordinate) { response , error in
            if let address = response?.firstResult() {
                let lines = address.lines! as [String]
                var currentAddress = String()
                currentAddress = lines.joined(separator: "\n")
            }
        }
        let loc: CLLocation = CLLocation(latitude:coordinate.latitude, longitude: coordinate.longitude)

        CLGeocoder().reverseGeocodeLocation(loc) { (placemarks, error) in
            if (error != nil)
            {
                print("reverse geodcode fail: \(error!.localizedDescription)")
            }
            let pm = placemarks! as [CLPlacemark]
            
            if pm.count > 0 {
                let pm = placemarks![0]
                let countryID = self.result?.country.filter({$0.name == pm.country ?? ""})
                
                self.countryModel.countryId = countryID?.first?.id ?? 0
                self.countryModel.countryCode = self.locale(for: pm.country ?? "")
                self.countryModel.countryName = pm.country ?? ""
                self.countryModel.city = pm.locality ?? ""
                self.countryModel.state = pm.administrativeArea ?? ""
                self.countryModel.lat = Float(coordinate.latitude)
                self.countryModel.lon = Float(coordinate.longitude)
                self.addDetailVC?.updateCountryStatus(countryVal: self.countryModel, index: self.index)
            }
        }
    }
    private func locale(for fullCountryName : String) -> String {
        let locales : String = ""
        for localeCode in NSLocale.isoCountryCodes {
            let identifier = NSLocale(localeIdentifier: localeCode)
            let countryName = identifier.displayName(forKey: NSLocale.Key.countryCode, value: localeCode)
            if fullCountryName.lowercased() == countryName?.lowercased() {
                return localeCode
            }
        }
        return locales
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool {
        textField.resignFirstResponder()
    }
}
extension AddDetailsTableViewCell: UITextViewDelegate {
    func textViewDidChange(_ textView: UITextView) {
        let size = textView.bounds.size
        let newSize = textView.sizeThatFits(CGSize(width: size.width, height: CGFloat.greatestFiniteMagnitude))
                
            // Resize the cell only when cell's size is changed
        if size.height != newSize.height {
            self.refreshData!()
        }
    }
}
