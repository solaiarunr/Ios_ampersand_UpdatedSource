//
//  ListMapViewController.swift
//  AirFinch_Swift
//
//  Created by Hitasoft on 12/02/20.
//  Copyright © 2020 BTMani. All rights reserved.
//

import UIKit
import GoogleMaps

class ListMapViewController: UIViewController {
    @IBOutlet weak var mapView: GMSMapView!
    @IBOutlet weak var collectionView: UICollectionView!
    var viewModel = FilterViewModel()
    var filterStruct = FilterData()
    var filterData = [ExploreListing]()
    var offset = 0
    var limit = 10
    var isFound = true
    var currentlyVisibleCell = 0
    
    override func viewDidLoad() {
        super.viewDidLoad()
        self.configUI()
        // Do any additional setup after loading the view.
    }
    override func viewWillAppear(_ animated: Bool) {
        self.navigationController?.isNavigationBarHidden = true
    }
    func configUI() {
        self.collectionView.register(UINib(nibName: "ListCollectionViewCell", bundle: nil), forCellWithReuseIdentifier: "ListCollectionViewCell")
        self.offset = 0
        self.loadData()

    }
    @objc func refresh(_ sender:AnyObject) {
        self.isFound = true
        self.offset = 0
        self.mapView.clear()
        self.collectionView.reloadData()
        self.loadData()
    }
    func loadData() {
        self.viewModel.getFilterData(filterStuct: filterStruct, offset: "\(offset)", limit: "\(limit)", onSuccess: { (success) in
            if self.viewModel.filterData?.status == false {
                self.isFound = false
            }
            else {
                if self.viewModel.filterData?.result != nil {
                    self.filterData += self.viewModel.filterData!.result
                }
                self.mapView.clear()
                self.updateMapView()
                self.collectionView.reloadData()
            }
        }) { (failure) in
            print(failure)
        }
    }
    
    @IBAction func closeButtonAct(_ sender: UIButton) {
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
extension ListMapViewController: UICollectionViewDelegate, UICollectionViewDataSource, UICollectionViewDelegateFlowLayout {
    func collectionView(_ collectionView: UICollectionView, layout collectionViewLayout: UICollectionViewLayout, sizeForItemAt indexPath: IndexPath) -> CGSize {
        let cellSize = CGSize(width: (collectionView.bounds.width - (3 * 10))/1.3, height: 250)
        return cellSize
    }
    func collectionView(_ collectionView: UICollectionView, numberOfItemsInSection section: Int) -> Int {
        return self.filterData.count
    }
    
    func collectionView(_ collectionView: UICollectionView, cellForItemAt indexPath: IndexPath) -> UICollectionViewCell {
        let cell = collectionView.dequeueReusableCell(withReuseIdentifier: "ListCollectionViewCell", for: indexPath) as! ListCollectionViewCell
        cell.loadRecentData(filterData[indexPath.row])
        cell.didButton.isHidden = true
        if indexPath.row == currentlyVisibleCell {
            cell.shadowView.isHidden = false
            cell.shadowView.backgroundColor = UIColor(named: "accent") ?? .white
        }
        else {
            cell.shadowView.isHidden = true
        }
        if self.filterData.count >= 10 &&  indexPath.row == (self.filterData.count - 1) && self.isFound == true {
            self.offset = self.filterData.count
            self.loadData()
        }
        cell.imageViewHeight.constant = 150
        //        let marker
        return cell
    }
    func collectionView(_ collectionView: UICollectionView, didSelectItemAt indexPath: IndexPath) {
        if self.filterData.count > indexPath.row {
            let pageObj = DetailListViewController()
            pageObj.listID = self.filterData[indexPath.row].listId ?? ""
            self.navigationController?.pushViewController(pageObj, animated: true)
        }
    }
//    func createImage(_ price: String, color: UIColor, image: UIImage) -> UIImage {
//        //count is the integer that has to be shown on the marker
//        let color = color
//        // the string to colorize
//        let paragraph = NSMutableParagraphStyle()
//        paragraph.alignment = .center
//        
//        let attrs = [NSAttributedString.Key.foregroundColor: color, NSAttributedString.Key.font: fontRegular12, NSAttributedString.Key.paragraphStyle: paragraph]
//        let attrStr = NSAttributedString(string: price, attributes: attrs as [NSAttributedString.Key : Any])
//        // The image on which text has to be added
//        UIGraphicsBeginImageContext(image.size)
//        image.draw(in: CGRect(x: CGFloat(0), y: CGFloat(0), width: CGFloat(60), height: CGFloat(40)))
//        let rect = CGRect(x: CGFloat(0), y: CGFloat(10), width: CGFloat(60), height: CGFloat(30))
//        
//        attrStr.draw(in: rect)
//        
//        let markerImage = UIGraphicsGetImageFromCurrentImageContext()!
//        UIGraphicsEndImageContext()
//        return markerImage
//    }
    func createImage(_ price: String, color: UIColor, image: UIImage, heightScale: CGFloat = 0.7) -> UIImage {
        let paragraph = NSMutableParagraphStyle()
        paragraph.alignment = .center
        
        let attrs: [NSAttributedString.Key: Any] = [
            .foregroundColor: color,
            .font: fontRegular12,
            .paragraphStyle: paragraph
        ]
        
        let attrStr = NSAttributedString(string: price, attributes: attrs)
        
        // Adjusted height while keeping width the same
        let newHeight = image.size.height * heightScale
        let newSize = CGSize(width: image.size.width, height: newHeight)
        
        UIGraphicsBeginImageContextWithOptions(newSize, false, 0.0)
        
        // Draw image scaled to new height
        image.draw(in: CGRect(origin: .zero, size: newSize))
        
        // Text rect centered
        let textRect = CGRect(
            x: 0,
            y: CGFloat(11),
            width: newSize.width,
            height: fontRegular12!.lineHeight
        )
        print("wdbwjh",(newSize.height-4 - fontRegular12!.lineHeight) / 2)
        print("wdbwjh1",(newSize.height - fontRegular12!.lineHeight))
        
        attrStr.draw(in: textRect)
        
        let markerImage = UIGraphicsGetImageFromCurrentImageContext()!
        UIGraphicsEndImageContext()
        
        return markerImage
    }


    func updateMapView() {
        self.mapView.clear()
        self.mapView.delegate = self
        for index in 0..<filterData.count{
            // Create Image
            var image = UIImage()
            if index == currentlyVisibleCell {
                image = self.createImage("\(filterData[index].currency ?? "") \(filterData[index].price ?? 0)", color: UIColor(named: "White") ?? .white, image: #imageLiteral(resourceName: "commentColored"))
            }
            else {
//                image = self.createImage("\(filterData[index].currency ?? "") \(filterData[index].price ?? 0)", color: UIColor(named: "secondary_text") ?? .white, image: #imageLiteral(resourceName: "comment"))
                
                let currentLocation = "\(filterData[index].lat ?? ""),\(filterData[index].lon ?? "")"
                let pricesAtLocation = filterData
                    .filter { "\($0.lat ?? ""),\($0.lon ?? "")" == currentLocation }
                    .map { "\($0.currency ?? "") \($0.price ?? 0)" }
                    .joined(separator: "\n")
                image = self.createImage(pricesAtLocation, color: UIColor(named: "secondary_text") ?? .white, image: #imageLiteral(resourceName: "comment"))
            }
            
            let markerView = UIImageView(image: image)
            // Add Info window on map
            if index == currentlyVisibleCell {
                markerView.tintColor = UIColor(named: "accent") ?? .white
                let camera = GMSCameraPosition.camera(withLatitude: (Double(filterData[index].lat) ?? 0), longitude: (Double(filterData[index].lon) ?? 0), zoom: 10)
                self.mapView.animate(to: camera)
            }
            else {
                markerView.tintColor = UIColor(named: "White") ?? .white
            }

            let marker = GMSMarker()
            marker.position = CLLocationCoordinate2D(latitude: (Double(filterData[index].lat) ?? 0), longitude: (Double(filterData[index].lon) ?? 0))
            marker.iconView = markerView
            markerView.tag = index
            markerView.isUserInteractionEnabled = true
            markerView.addGestureRecognizer(UITapGestureRecognizer(target: self, action: #selector(self.markerAct(_:))))
            if index == currentlyVisibleCell {
                marker.map = self.mapView
            }
            else {
                if self.filterData[currentlyVisibleCell] != self.filterData[index] {
                    marker.map = self.mapView
                }
            }
            
            // update status Color
            if let cell = self.collectionView.cellForItem(at: IndexPath(row: index, section: 0)) as? ListCollectionViewCell {
                if index == currentlyVisibleCell {
                    cell.shadowView.isHidden = false
                    cell.shadowView.backgroundColor = UIColor(named: "accent") ?? .white
                }
                else {
                    cell.shadowView.isHidden = true
                }
            }
        }
    }
    @objc func markerAct(_ sender: UITapGestureRecognizer) {
        

    }
    func scrollViewWillEndDragging(_ scrollView: UIScrollView, withVelocity velocity: CGPoint, targetContentOffset: UnsafeMutablePointer<CGPoint>) {
        targetContentOffset.pointee = scrollView.contentOffset
        var indexes = self.collectionView.indexPathsForVisibleItems
        indexes.sort()
        var index = indexes.first!
        let cell = self.collectionView.cellForItem(at: index)!
        let position = self.collectionView.contentOffset.x - cell.frame.origin.x
        if UserDefaultModule.shared.getAppLanguage().capitalized == "Arabic" {
            if position < cell.frame.size.width/2 {
                index.row = index.row+1
            }
        }
        else {
            if position > cell.frame.size.width/2 {
                index.row = index.row+1
            }
        }
        
        self.currentlyVisibleCell = index.row
        self.updateMapView()
        self.collectionView.scrollToItem(at: index, at: .left, animated: true)
    }
}
extension ListMapViewController: GMSMapViewDelegate {
    func mapView(_ mapView: GMSMapView, didTapInfoWindowOf marker: GMSMarker) {
        print("hello")
    }
    func mapView(_ mapView: GMSMapView, didTap marker: GMSMarker) -> Bool {
        let tag = marker.iconView?.tag ?? 0
        //        let tag = sender.view?.tag ?? 0
        let index = IndexPath(item: tag, section: 0)
        self.currentlyVisibleCell = tag
        self.updateMapView()
        self.collectionView.scrollToItem(at: index, at: .left, animated: true)
        
        return true
    }
}
