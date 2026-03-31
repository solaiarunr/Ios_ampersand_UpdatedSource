//
//  DetailVideoTableViewCell.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 05/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import WebKit
import AVKit
import GoogleMaps
import GooglePlaces
import MapKit

class DetailVideoTableViewCell: UITableViewCell,WKNavigationDelegate {
    
    @IBOutlet weak var zoneView: UIView!
    @IBOutlet weak var locationTitleLabel: UILabel!
    @IBOutlet weak var mapImageView: UIImageView!
    @IBOutlet weak var mapView: UIView!
    @IBOutlet weak var webView: WKWebView!
    @IBOutlet weak var titleLbl: UILabel!
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
        // Initialization code
    }
    func configUI() {
        self.locationTitleLabel.backgroundColor = #colorLiteral(red: 1.0, green: 1.0, blue: 1.0, alpha: 1.0)
        self.locationTitleLabel.layer.cornerRadius = 10
        self.locationTitleLabel.clipsToBounds = true
        self.locationTitleLabel.config(color: UIColor(named: "TitleColor") ?? .white, font: fontRegular12, align: .center, text: "")
        self.titleLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regular17, align: .left, text: "location")
        self.zoneView.cornerViewRadius()
        self.zoneView.backgroundColor = UIColor(red: 0/255.0, green: 125.0/255.0, blue: 140.0/255.0, alpha: 0.3)
        self.zoneView.setViewBorder(color: UIColor(named: "accent") ?? .white)
        self.webView.navigationDelegate = self
        
    }
    func loadData(result: viewDetailsResut, index: Int) {
        if index == 11 {
            self.mapView.isHidden = true
            self.webView.isHidden = false
            let url = result.videoUrl
            self.titleLbl.config(color: UIColor(named: "TitleColor") ?? .white, font: regularFont, align: .left, text: "ref_video")
            //Get video ID
            do {
                let regex = try NSRegularExpression(pattern: "(?<=v(=|/))([-a-zA-Z0-9_]+)|(?<=youtu.be/)([-a-zA-Z0-9_]+)", options: .caseInsensitive)
                let match = regex.firstMatch(in: url ?? "", options: .reportProgress, range: NSMakeRange(0, (url?.lengthOfBytes(using: String.Encoding.utf8))!))
                let range = match?.range(at: 0)
                if range != nil {
                    let youTubeID = (url as! NSString).substring(with: range!)
                    self.loadYoutube(videoID: youTubeID)
                }
                
            } catch {
                print(error)
            }
            //Other method to get video ID using extension
            print(url?.youtubeID as Any)
        }
        else {
            self.locationTitleLabel.text = result.address
            self.mapView.isHidden = false
            self.webView.isHidden = true
            let url = "https://maps.googleapis.com/maps/api/staticmap?center=" + "\(result.lat ?? 0),\(result.lon ?? 0)" + "&zoom=16&size=200x200&maptype=roadmap&key=" + GOOGLE_API_KEY
            self.mapImageView.sd_setImage(with: URL(string: url), placeholderImage: nil)
            
            [zoneView,mapImageView].forEach{
                $0?.addTapGesture { [self] in
                    openMaps(lat: result.lat, long: result.lon, address: result.address)
                }
            }
        }
    }
    func isGoogleMapsInstalled() -> Bool {
        if let googleMapsURL = URL(string: "comgooglemaps://"), UIApplication.shared.canOpenURL(googleMapsURL) {
            return true
        } else {
            return false
        }
    }
    private func openMaps(lat: Float,long: Float,address: String?){
        let latitude = Double(lat) // Custom latitude
        let longitude = Double(long) // Custom longitude
        /*if isGoogleMapsInstalled(){
            let googleMapsURLString = "comgooglemaps://?q=\(latitude),\(longitude)"
            if let googleMapsURL = URL(string: googleMapsURLString), UIApplication.shared.canOpenURL(googleMapsURL) {
                UIApplication.shared.open(googleMapsURL, options: [:], completionHandler: nil)
            }else{
                openAppleMaps(latitude: Double(lat), longitude: Double(long),name: address)
            }
        }else {
            // Google Maps not installed, handle the scenario
            print("Google Maps not installed.")*/
            openAppleMaps(latitude: latitude, longitude: longitude,name: address)
        /*}*/
    }
    private func openAppleMaps(latitude: Double, longitude: Double, name: String? = nil) {
        
//        let safariURLString = "https://www.google.com/maps/search/?api=1&query=\(latitude),\(longitude)"
//           
//           guard let safariURL = URL(string: safariURLString) else {
//               print("Invalid URL")
//               return
//           }
//           
//           UIApplication.shared.open(safariURL, options: [:], completionHandler: nil)
//
//        let googleMapsURLString = "https://www.google.com/maps/search/?api=1&query=\(latitude),\(longitude)"
//            
//            guard let googleMapsURL = URL(string: googleMapsURLString) else {
//                print("Invalid URL")
//                return
//            }
//            
//        UIApplication.shared.open(googleMapsURL, options: [:], completionHandler: nil)
        
        let coordinates = CLLocationCoordinate2D(latitude: latitude, longitude: longitude)
        let placemark = MKPlacemark(coordinate: coordinates)

        let mapItem = MKMapItem(placemark: placemark)
        mapItem.name = name // Optional name for the location

        // Open the location in Apple Maps
        mapItem.openInMaps(launchOptions: [MKLaunchOptionsMapCenterKey: NSValue(mkCoordinate: coordinates)])
    }
    func loadYoutube(videoID:String) {
        guard let youtubeURL = URL(string: "https://www.youtube.com/embed/\(videoID)") else {
            return
        }
        webView.load(URLRequest(url: youtubeURL))
    }
    //MARK:- Generate Thumbnail Functions
    
    override func setSelected(_ selected: Bool, animated: Bool) {
        super.setSelected(selected, animated: animated)
        
        // Configure the view for the selected state
    }
    
}
extension UIImage {
    convenience init?(withContentsOfUrl imageUrlString: String) throws {
        let imageUrl = URL(string: imageUrlString)!
        let imageData = try Data(contentsOf: imageUrl)
        
        self.init(data: imageData)
    }
    
}

extension String {
    var youtubeID: String? {
        let pattern = "((?<=(v|V)/)|(?<=be/)|(?<=(\\?|\\&)v=)|(?<=embed/))([\\w-]++)"
        
        let regex = try? NSRegularExpression(pattern: pattern, options: .caseInsensitive)
        let range = NSRange(location: 0, length: count)
        
        guard let result = regex?.firstMatch(in: self, range: range) else {
            return nil
        }
        return (self as NSString).substring(with: result.range)
    }
    
}
private var tapActionKey: UInt8 = 0

extension UIView {
    private var tapAction: (() -> Void)? {
        get {
            return objc_getAssociatedObject(self, &tapActionKey) as? () -> Void
        }
        set {
            objc_setAssociatedObject(self, &tapActionKey, newValue, .OBJC_ASSOCIATION_RETAIN)
        }
    }

    func addTapGesture(action: @escaping () -> Void) {
        let tapGesture = UITapGestureRecognizer(target: self, action: #selector(handleTap))
        self.isUserInteractionEnabled = true
        self.addGestureRecognizer(tapGesture)
        self.tapAction = action
    }

    @objc private func handleTap() {
        tapAction?()
    }
}
