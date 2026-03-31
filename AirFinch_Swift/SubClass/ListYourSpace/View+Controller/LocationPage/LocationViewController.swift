//
//  LocationViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 30/01/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import GoogleMaps
import GooglePlaces
//import GooglePlacePicker
import DropDown

class LocationViewController: UIViewController {
    
    @IBOutlet weak var locationButton: UIButton!
    @IBOutlet weak var nextButton: UIButton!
    @IBOutlet weak var mapView: GMSMapView!
    @IBOutlet weak var locationTextField: UITextField!
    @IBOutlet weak var titleLabel: UILabel!
    var createListViewModel = ListViewModel()
    let child = SpinnerViewController()
    
    var locationManager = CLLocationManager()
    var fetcher: GMSAutocompleteFetcher?
    var locationArray = NSMutableArray()
    var placesClient: GMSPlacesClient!
    var titleTxt = ""
    var SelectedCoordination = CLLocationCoordinate2D()
    let dropDown = DropDown()
    var viewModel: SettingViewModel?
    
    var profileDataDict = NSMutableDictionary ()
        
    override func viewDidLoad() {
        super.viewDidLoad()
                // Do any additional setup after loading the view.
    }
    
    override func viewWillAppear(_ animated: Bool) {
        NotificationCenter.default.addObserver(self, selector: #selector(self.barButtonAction(_:)), name: Notification.Name("BarButtonAction"), object: nil)
        self.getUserProfileData()
        self.configUI()
        self.removeSpinnerView(self.child)
    }
    override func viewWillDisappear(_ animated: Bool) {
        NotificationCenter.default.removeObserver(self, name: Notification.Name("BarButtonAction"), object: nil)
        self.dropDown.hide()
    }
    
    func configUI() {
        self.navigationController?.isNavigationBarHidden = false
        self.navigationController?.NavigationBarWithBackButtonAndTitle(title: (Utility().language().value(forKey: "location") as? String ?? "location"), fColor: "TitleColor", fontName: fontRegular18, imageName: "close", isLeft: true, vc: self, transparantView: false)

        self.locationButton.cornerMiniumRadius()
        placesClient = GMSPlacesClient.shared()
        self.titleLabel.config(color: UIColor(named: "primary_text") ?? .white, font: fontsemi25, align: .left, text: "firstname")
        self.titleLabel.text = (Utility().language().value(forKey: "what_city_is_your") as? String ?? "") + " " + "item" + " " + (Utility().language().value(forKey: "located_inQ") as? String ?? "")
        self.locationTextField.returnKeyType = .search
        self.locationTextField.config(color: UIColor(named: "TitleColor") ?? .white, align: .left, placeHolder: "location", Font: fontRegular)
        
        locationManager = CLLocationManager()
        locationManager.delegate = self
        self.locationManager.requestWhenInUseAuthorization()
        self.locationManager.startUpdatingLocation()
        locationManager.startMonitoringSignificantLocationChanges()
        
        fetcher = GMSAutocompleteFetcher.init()
        fetcher?.delegate = self
        
        
        // MARK: Single Country Personalization
        let fetcherFilter = GMSAutocompleteFilter()
        fetcherFilter.country = "PH"
        //fetcherFilter.type = .address
        fetcherFilter.type = .noFilter
        self.fetcher?.autocompleteFilter = fetcherFilter
         
        
        //self.fetcher?.autocompleteFilter?.type = .city
        self.fetcher?.autocompleteFilter?.type = .noFilter
        
        self.nextButton.cornerRoundRadius()
        self.nextButton.backgroundColor = UIColor(named: "accent") ?? .white
        self.getCurrentLocation()
        dropDown.hide()
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            nextButton.transform = CGAffineTransform(rotationAngle: CGFloat.pi)
        }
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
    func configDropDownView() {
        dropDown.anchorView = self.locationTextField // UIView or UIBarButtonItem
        dropDown.bottomOffset = CGPoint(x: 0, y:(dropDown.anchorView?.plainView.bounds.height)!)
        dropDown.width = self.locationTextField.frame.width
        let countryVal = self.locationArray
        var countryArray = [String]()
        for country in self.locationArray {
            let countryDict = country as! Dictionary<String, Any>
            countryArray.append(countryDict["address_full"] as? String ?? "")
            
        }
        // The list of items to display. Can be changed dynamically
        dropDown.dataSource = countryArray
        dropDown.selectionAction = { [unowned self] (index: Int, item: String) in
            self.locationTextField.text = item
             let countryDict = self.locationArray[index] as! Dictionary<String, Any>
            self.getPlaceDetails(countryDict["placeID"] as? String ?? "")

//            let countryVal = countryVal[index] as! Dictionary<String, Any>
//            self.countryID = "\(countryVal["id"] as? Int ?? 0)"
          print("Selected item: \(item) at index: \(index)")
        }
        // Will set a custom width instead of the anchor view width
        
    }
    func getCurrentLocation(){
        self.mapView.delegate = self
        self.mapView.isMyLocationEnabled = true
        self.mapView.settings.myLocationButton = false
        self.mapView.mapType = .normal
        
        placesClient.currentPlace(callback: { (placeLikelihoods, error) -> Void in
            guard error == nil else {
                print("Current Place error: \(error!.localizedDescription)")
                return
            }
            
            if let placeLikelihoods = placeLikelihoods {
                for likelihood in placeLikelihoods.likelihoods {
                    let place = likelihood.place
                    print("Current Place name \(place.name) at likelihood \(likelihood.likelihood)")
                    print("Current Place address \(place.formattedAddress!)")
                    print("Current Place attributions \(place.attributions)")
                    print("Current PlaceID \(place.placeID)")
                }
            }
        })
    }
    
    @objc func getUserProfileData(){
        // Prepare params
        let requestDict = NSMutableDictionary.init()
        requestDict.setValue(UserDefaultModule().getCurrentUserID(), forKey: "user_id")
        let getsearchData = CallParsingFunction()
        
        getsearchData.getUserProfileDetails(user_id: UserDefaultModule().getCurrentUserID()! as String, host_id: "", onSuccess:
        {
            response in
            print(response)
            self.profileDataDict.removeAllObjects()
            self.profileDataDict.addEntries(from: response.object(forKey: "result") as! [AnyHashable : Any])
            
            print("self.profileDataDict:\(self.profileDataDict)")
            UserDefaultModule.shared.setLoginData(self.profileDataDict)
            
            if self.profileDataDict.object(forKey: "email_verified") as? String ?? "" == "false" {
                UserDefaultModule.shared.setEmailVerifyStatus(isVerified: false)
            }
            else {
                UserDefaultModule.shared.setEmailVerifyStatus(isVerified: true)
            }
        
           if (self.profileDataDict.object(forKey: "account_number") as? String ?? "" == "") || (self.profileDataDict.object(forKey: "account_holder_name") as? String ?? "" == "") || (self.profileDataDict.object(forKey: "bank_code") as? String ?? "" == ""){
               UserDefaultModule.shared.setAccountVerifyStatus(isVerified: false)
           }else {
               UserDefaultModule.shared.setAccountVerifyStatus(isVerified: true)
           }
        
            if (self.profileDataDict.object(forKey: "phone_verified") as? String ?? "" == "false") {
               UserDefaultModule.shared.setphoneVerifyStatus(isVerified: false)
            }else {
               UserDefaultModule.shared.setphoneVerifyStatus(isVerified: true)
            }
        
            if (self.profileDataDict.object(forKey: "profile_verified") as? String ?? "" == "true") {
                if self.profileDataDict.object(forKey: "user_id") as? String ?? "" == UserDefaultModule().getCurrentUserID() as? String ?? ""{
                    UserDefaultModule.shared.setprofileVerifyStatus(isVerified: true)
                }
            }else {
                UserDefaultModule.shared.setprofileVerifyStatus(isVerified: false)
            }
        
            if let adress_status = self.profileDataDict.object(forKey: "shipping_address") as? NSDictionary {
                if adress_status.value(forKey: "address_two") as? String ?? "" == "" {
                    UserDefaultModule.shared.setaddressVerifyStatus(isVerified: false)
                }else {
                    UserDefaultModule.shared.setaddressVerifyStatus(isVerified: true)
                }
            }else {
                UserDefaultModule.shared.setaddressVerifyStatus(isVerified: false)
            }
            
        }, onFailure: {errorResponse in
            //            Utility().stopAnimation(viewController: self)
            print(errorResponse ?? "Error")
        })
    }
    
    @IBAction func nexButtonAct(_ sender: UIButton) {
        if self.locationTextField.text != ""  && CreateListModel.shared.state != "" && CreateListModel.shared.city != "" && CreateListModel.shared.country == "Philippines" {
            self.createSpinnerView(child)
                self.createListViewModel.createList(status: "incomplete", onSuccess: { (success) in
                    
                    if self.createListViewModel.viewModel?.status == true {
                        self.removeSpinnerView(self.child)
                        let pageObj = ListProgressPage()
                        if let vm = self.viewModel {
                            pageObj.viewModel = vm
                        }
                        pageObj.result = self.createListViewModel.viewModel?.result
                        pageObj.result?.instantBook = ""
                        self.navigationController?.pushViewController(pageObj, animated: true)
                    }
                    else {
                        //let alert = UIAlertController(title: "Create Listing", message: self.createListViewModel.viewModel?.message, preferredStyle: .alert)
                        
                        print("UserDefaultModule.shared.getEmailVerifyStatus():\(UserDefaultModule.shared.getEmailVerifyStatus())")
                        print("UserDefaultModule.shared.getaddressVerifyStatus():\(UserDefaultModule.shared.getaddressVerifyStatus())")
                        print("UserDefaultModule.shared.getphoneVerifyStatus():\(UserDefaultModule.shared.getphoneVerifyStatus())")
                        print("UserDefaultModule.shared.getprofileVerifyStatus():\(UserDefaultModule.shared.getprofileVerifyStatus())")
                        print("UserDefaultModule.shared.getAccountVerifyStatus():\(UserDefaultModule.shared.getAccountVerifyStatus())")
                        
                        let alert = UIAlertController(title: "", message: Utility().language().value(forKey: "info_error") as? String ?? "", preferredStyle: .alert)
                        let action = UIAlertAction(title: "OK", style: .cancel) { (UIAlertAction) in
                     //       if self.createListViewModel.viewModel?.accountStatus == "2"{
                            //Payout is Seperate page
                            /*
                                if UserDefaultModule.shared.getEmailVerifyStatus() == false || UserDefaultModule.shared.getaddressVerifyStatus() == false || UserDefaultModule.shared.getphoneVerifyStatus() == false || UserDefaultModule.shared.getprofileVerifyStatus() == false {
                                    let pageObj = editProfilePage()
                                    pageObj.profileDict = self.profileDataDict
                                    self.navigationController?.pushViewController(pageObj, animated: true)
                                }else{
                                    if UserDefaultModule.shared.getAccountVerifyStatus() == false {
                                        let pageObj = PayoutPage()
                                        pageObj.profileDict = self.profileDataDict
                                        self.navigationController?.pushViewController(pageObj, animated: true)
                                    }
                                }
                             */
                                
//                            }else{
//
//                            }
                            //bank details in edit profile page
                            let pageObj = editProfilePage()
                            pageObj.profileDict = self.profileDataDict
                            self.navigationController?.pushViewController(pageObj, animated: true)
                        }
                        alert.addAction(action)
                        self.present(alert, animated: true, completion: nil)
                    }
                    self.nextButton.isUserInteractionEnabled = true
                }, onFailure: { (failiure) in
                    self.removeSpinnerView(self.child)
                    self.nextButton.isUserInteractionEnabled = true
                    print(failiure)
                })
        }
        else
        {
            if self.locationTextField.text == ""  {
                self.view.makeToast(Utility().language().value(forKey: "location_from_dropdown") as? String ?? "location_from_dropdown")
            }else if CreateListModel.shared.country != "Philippines" {
                self.view.makeToast(Utility().language().value(forKey: "Kindly_select_country") as? String ?? "Kindly_select_country")
            }
            else {
                self.view.makeToast(Utility().language().value(forKey: "please_enter_valid_location") as? String ?? "please_enter_valid_location")
                
            }
        }
    }
    
    @IBAction func locationButtonAct(_ sender: UIButton) {
        guard let lat = self.mapView.myLocation?.coordinate.latitude,
              let lng = self.mapView.myLocation?.coordinate.longitude else { return }
        self.locationManager.startUpdatingLocation()
        self.locationManager.startMonitoringSignificantLocationChanges()
        let camera = GMSCameraPosition.camera(withLatitude: lat ,longitude: lng , zoom: 17)
        self.mapView.animate(to: camera)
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
extension LocationViewController: CLLocationManagerDelegate, GMSMapViewDelegate, GMSAutocompleteViewControllerDelegate {
    func viewController(_ viewController: GMSAutocompleteViewController, didAutocompleteWith place: GMSPlace) {
        let camera = GMSCameraPosition.camera(withLatitude: place.coordinate.latitude, longitude: place.coordinate.longitude, zoom: 17.0)
        self.mapView.camera = camera
        self.navigationController?.dismiss(animated: true, completion: nil)
    }
    
    func viewController(_ viewController: GMSAutocompleteViewController, didFailAutocompleteWithError error: Error) {
        print("your Auto Complete Error is \(error)")
    }
    
    func wasCancelled(_ viewController: GMSAutocompleteViewController) {
        self.navigationController?.dismiss(animated: true, completion: nil)
    }
    func locationManager(_ manager: CLLocationManager, didUpdateLocations locations: [CLLocation]) {
        let location = locations.last!
        let camera = GMSCameraPosition.camera(withLatitude: (location.coordinate.latitude), longitude: (location.coordinate.longitude), zoom: 17.0)
        self.mapView.animate(to: camera)
        self.locationManager.stopUpdatingLocation()
        self.SelectedCoordination = (location.coordinate)
        // Set Current Location
        let geocoder = GMSGeocoder()
        geocoder.reverseGeocodeCoordinate(location.coordinate) { response , error in
            if let address = response?.firstResult() {
                let lines = address.lines! as [String]
                var currentAddress = String()
                currentAddress = lines.joined(separator: "\n")
                self.locationTextField.text = lines.joined(separator: "\n")
            }
        }
        self.setAddress(coordinate: self.SelectedCoordination)
    }
    func mapView(_ mapView: GMSMapView, idleAt position: GMSCameraPosition) {
//        self.locationButton.isHidden = true
    }
    
    func mapView(_ mapView: GMSMapView, willMove gesture: Bool) {
//        self.locationButton.isHidden = false
        if (gesture){
            mapView.selectedMarker = nil
        }
    }
    
    func setAddress(coordinate:CLLocationCoordinate2D) {
        let camera = GMSCameraPosition.camera(withLatitude: (coordinate.latitude), longitude: (coordinate.longitude), zoom: 17)
        self.mapView.animate(to: camera)

        
        let loc: CLLocation = CLLocation(latitude:coordinate.latitude, longitude: coordinate.longitude)

        CLGeocoder().reverseGeocodeLocation(loc) { (placemarks, error) in
            if (error != nil)
            {
                print("reverse geodcode fail: \(error!.localizedDescription)")
            }
            let pm = placemarks! as [CLPlacemark]
            
            if pm.count > 0 {
                let pm = placemarks![0]
                let countryID = self.viewModel?.adminListData?.result.country.filter({$0.name == pm.country ?? ""})
//                CreateListModel.shared.country_id = "\(countryID?.first?.id ?? 0)"
                print("countrychecking: \(pm.country)")
                CreateListModel.shared.country = pm.country ?? ""
                CreateListModel.shared.city = pm.locality ?? ""
                CreateListModel.shared.state = (pm.administrativeArea ?? pm.subAdministrativeArea ?? "")
                CreateListModel.shared.latitude = "\(coordinate.latitude)"
                CreateListModel.shared.longitude = "\(coordinate.longitude)"
            }
        }
    }
    func reverseGeoCoding(location: String) {
        let geoCoder = CLGeocoder()
        geoCoder.geocodeAddressString(location) { (placemarks, error) in
             guard
                       let placemarks = placemarks,
                       let location = placemarks.first?.location
                   else {
                       // handle no location found
                       return
                   }
        }
    }
    
}
extension LocationViewController: UITextFieldDelegate {
    func textFieldShouldBeginEditing(_ textField: UITextField) -> Bool {
        self.locationManager.stopUpdatingLocation()
        locationManager.stopMonitoringSignificantLocationChanges()
        self.dropDown.hide()
        return true
    }
    func textFieldDidEndEditing(_ textField: UITextField) {
        self.searchForRide(textField: textField)
        print(textField.text!)
    }
    func textFieldShouldReturn(_ textField: UITextField) -> Bool
    {
        //        textField.resignFirstResponder()
        self.searchForRide(textField: textField)
        return true
    }
    func textField(_ textField: UITextField, shouldChangeCharactersIn range: NSRange, replacementString string: String) -> Bool
    {
//        CreateListModel.shared.country_id = ""
        CreateListModel.shared.state = ""
        CreateListModel.shared.city = ""
        fetcher?.sourceTextHasChanged(textField.text!+string)
        return true
        
    }
    func searchForRide(textField:UITextField)  {
        textField.resignFirstResponder()
    }
}
//MARK: Location auto complete fetcher
extension LocationViewController: GMSAutocompleteFetcherDelegate {
    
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
            configDropDownView()
            DispatchQueue.main.async {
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
}
