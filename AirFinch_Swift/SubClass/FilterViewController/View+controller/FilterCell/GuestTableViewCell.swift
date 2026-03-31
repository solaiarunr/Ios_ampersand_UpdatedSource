//
//  GuestTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import SwiftRangeSlider
import DropDown
import GoogleMaps
import GooglePlaces
import SwiftyJSON

protocol locationFilterDelegate {
    func locationFilterAct(filterStruct: FilterData,didSelect:Bool)
}

class GuestTableViewCell: UITableViewCell {
    
    @IBOutlet weak var dividerView: UIView!
    @IBOutlet weak var rangeSlideer: RangeSlider!
    @IBOutlet weak var maxPriceLabel: UILabel!
    @IBOutlet weak var minPriceLabel: UILabel!
    @IBOutlet weak var priceStackView: UIStackView!
    @IBOutlet weak var textField: UITextField!
    @IBOutlet weak var shadowView: UIView!
    @IBOutlet weak var images: UIImageView!
    @IBOutlet weak var actionButton: UIButton!
    
    var fetcher: GMSAutocompleteFetcher?
    var placesClient: GMSPlacesClient!
    var SelectedCoordination = CLLocationCoordinate2D()
    var locationArray = NSMutableArray()
    let dropDown = DropDown()
    var result: AdminResultModel?
    var filterStruct = FilterData()
    var delegate: locationFilterDelegate?
    var index = 0
    
    var didselect = false
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.maxPriceLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .left, text: "")
        self.minPriceLabel.config(color: UIColor(named: "primary_text") ?? .white, font: regularFont, align: .left, text: "")
        self.maxPriceLabel.text = "5000+"
        self.minPriceLabel.text = "0"
        self.dividerView.isHidden = true
        self.shadowForView()
        self.textField.delegate = self
        fetcher = GMSAutocompleteFetcher.init()
        fetcher?.delegate = self
       // self.fetcher?.autocompleteFilter?.type = .city
        self.fetcher?.autocompleteFilter?.type = .noFilter
        let fetcherFilter = GMSAutocompleteFilter()
      //  fetcherFilter.origin = CLLocation(latitude: UserDefaultModule.shared.getlocallat() ?? 0.0, longitude: UserDefaultModule.shared.getlocallon() ?? 0.0)
        fetcherFilter.country = "PH"
//        fetcherFilter.type = .address
        fetcherFilter.type = .noFilter
        self.fetcher?.autocompleteFilter = fetcherFilter
    }
    
    func shadowForView() {
        shadowView.layer.cornerRadius = 3
        shadowView.clipsToBounds = true
        shadowView.layer.borderColor = (UIColor(named: "primary_text") ?? .white).cgColor
        shadowView.layer.borderWidth = 0.5
        shadowView.layer.shadowColor = (UIColor(named: "fifth_text") ?? .white).cgColor
        shadowView.layer.shadowOffset = CGSize(width: 0.0, height: 0.0)
        shadowView.layer.shadowRadius = 3
        shadowView.layer.shadowOpacity = 0.3
    }
    func bookingViewAct() {
        self.priceStackView.isHidden = true
        self.dividerView.isHidden = false
        self.shadowView.isHidden = true
    }
    func guestViewAct(index: IndexPath) {
        self.index = index.section
        if index.section == 2 {
            self.priceStackView.isHidden = false
            self.rangeSlideer.isHidden = false
            self.shadowView.isHidden = true
        }else {
            if index.section == 0 {
                self.images.image = UIImage(named: "filter_location")
                self.textField.config(color: (UIColor(named: "primary_text") ?? .white), align: .left, placeHolder: "your_location", Font: regular14)
//                if filterStruct.location != "" {
//                    self.textField.text = filterStruct.location
//                }else {
//                    self.textField.config(color: (UIColor(named: "primary_text") ?? .white), align: .left, placeHolder: "search_location", Font: regular14)
//                }
            }else {
                self.images.image = UIImage(named: "filter_calender")
                self.textField.config(color: (UIColor(named: "primary_text") ?? .white), align: .left, placeHolder: "select_start_end_time", Font: regular14)
            }
            
            self.priceStackView.isHidden = true
            self.rangeSlideer.isHidden = true
            self.shadowView.isHidden = false
            self.dividerView.isHidden = true
        }
        
    }
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)

        // Configure the view for the selected state
    }
}

extension GuestTableViewCell: GMSAutocompleteFetcherDelegate, UITextFieldDelegate {
    func textFieldDidBeginEditing(_ textField: UITextField) {
        self.dropDown.hide()
    }
    
    func textFieldDidEndEditing(_ textField: UITextField) {
        if textField.text == ""{
            self.delegate?.locationFilterAct(filterStruct: self.filterStruct, didSelect: true)
        }else if textField.text != "" && didselect == false{
            self.delegate?.locationFilterAct(filterStruct: self.filterStruct, didSelect: false)
        }
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool {
        if self.index == 0 {
            self.didselect = false
            fetcher?.sourceTextHasChanged(textField.text!+string)
            return true
        }else {
            return false
        }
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
            print("item:\(item)")
            self.textField.text = item
            self.didselect = true
            let countryDict = self.locationArray[index] as! Dictionary<String, Any>
            self.getPlaceDetails(countryDict["placeID"] as? String ?? "")
            //filterStruct.location = countryDict["address_second"] as? String ?? ""
            filterStruct.location = countryDict["address_full"] as? String ?? ""
            print("Selected item: \(item) at index: \(index)")
        }
    }
    
    func didFailAutocompleteWithError(_ error: Error) {
        print("Did Fail Auto Complete With Error :\(error.localizedDescription)")
    }
    
    func didAutocomplete(with predictions: [GMSAutocompletePrediction]) {
        self.locationArray.removeAllObjects()
        for prediction in predictions{
           // print("prediction.distanceMeters:\(prediction.distanceMeters?.int64Value)")
            
           // let betweenDistance = prediction.distanceMeters
            
          //  if betweenDistance?.int64Value ?? 0 <= 15000  && betweenDistance != nil{
                let mutableDict = NSMutableDictionary()
                print("prediction value in predictions : \(prediction)")
                mutableDict.setValue(prediction.attributedPrimaryText.string, forKey: "address_first")
                mutableDict.setValue(prediction.attributedSecondaryText?.string, forKey: "address_second")
                mutableDict.setValue(prediction.placeID, forKey: "placeID")
                mutableDict.setValue(prediction.attributedFullText.string, forKey: "address_full")
                self.locationArray.addObjects(from: [mutableDict])
          //  }
        }
        if self.locationArray.count == 0{
            self.dropDown.hide()
        }else{
            self.configLocationDropDownView()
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
                self.filterStruct.lat = "\(coordinate.latitude)"
                self.filterStruct.lon = "\(coordinate.longitude)"
                
                print("coordinate.latitude:\(coordinate.latitude) coordinate.longitude:\(coordinate.longitude)")
                
                self.delegate?.locationFilterAct(filterStruct: self.filterStruct, didSelect: true)
//                
//                self.countryModel.countryId = countryID?.first?.id ?? 0
//                self.countryModel.countryCode = self.locale(for: pm.country ?? "")
//                self.countryModel.countryName = pm.country ?? ""
//                self.countryModel.city = pm.locality ?? ""
//                self.countryModel.state = pm.administrativeArea ?? ""
//                self.countryModel.lat = Float(coordinate.latitude)
//                self.countryModel.lon = Float(coordinate.longitude)
//                self.addDetailVC?.updateCountryStatus(countryVal: self.countryModel, index: self.index)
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

extension String {

    func toDate(withFormat format: String = "MMM dd, h:mm a")-> Date?{

        let dateFormatter = DateFormatter()
       // dateFormatter.timeZone = TimeZone(abbreviation: "GMT+0:00")
        //before "time_region"
        dateFormatter.timeZone = TimeZone.current
       // dateFormatter.locale = Locale(identifier: "en_US_POSIX")
        dateFormatter.dateFormat = format
        let date = dateFormatter.date(from: self)

        return date

    }
}
