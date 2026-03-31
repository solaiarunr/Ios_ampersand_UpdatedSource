//
//  VerifyCell.swift
//  AirFinch_Swift
//
//  Created by Sivakumar's MacBook Pro on 07/09/23.
//  Copyright © 2023 BTMani. All rights reserved.
//

import UIKit

class VerifyCell: UITableViewCell {
    
    @IBOutlet weak var headerLbl1: UILabel!
    @IBOutlet weak var headerLbl2: UILabel!
    @IBOutlet weak var uploadLbl: UILabel!
    @IBOutlet weak var uploadView: UIView!
    @IBOutlet weak var separatorView: UIView!
    @IBOutlet weak var uploadBtn: UIButton!
    
    @IBOutlet weak var visibleView: UIView!
    
    @IBOutlet weak var visibleLbl: UILabel!
    
    @IBOutlet weak var closeimage: UIImageView!
    
    
    @IBOutlet weak var pdfView: UIView!
    @IBOutlet weak var nameLbl: UILabel!
    
    
    override func awakeFromNib() {
        super.awakeFromNib()
        self.configUI()
    }
    func configUI() {
        self.headerLbl1.config(color: UIColor(named: "TitleColor") ?? .white, font: regular14, align: .left, text: "")
        self.headerLbl2.config(color: UIColor(named: "gray_color") ?? .white, font: fontRegular12, align: .left, text: "")
        self.nameLbl.config(color: UIColor(named: "gray_color") ?? .white, font: fontRegular12, align: .left, text: "")
       // self.visibleLbl.config(color: UIColor(named: "gray_color") ?? .white, font: fontRegular12, align: .left, text: "")
        self.visibleLbl.config(color: UIColor.white, font: fontRegular12, align: .left, text: "")
        self.uploadLbl.config(color: UIColor(named: "primary_dark") ?? .white, font: regular14, align: .center, text: "")
        
        self.uploadView.backgroundColor = UIColor(named: "view_color")
        self.uploadView.cornerViewMiniumRadius()
        self.visibleView.cornerViewMiniumRadius()
//        self.visibleView.layer.borderWidth = 0.3
//        self.visibleView.layer.borderColor = UIColor.lightGray.cgColor
        self.visibleView.backgroundColor = UIColor(named: "accent")
//        self.shadowForView()
    }
    
    func shadowForView() {
        visibleView.layer.masksToBounds = false
        visibleView.layer.shadowColor = UIColor.black.cgColor
       // visibleView.layer.shadowOpacity = 0.2
        visibleView.layer.shadowOffset = .zero
        visibleView.layer.shadowRadius = 1
        visibleView.layer.shouldRasterize = true
    }
    
}

extension UIView {
    func addDashedBorder() {
        let color = UIColor(named: "primary_dark")!

        let shapeLayer:CAShapeLayer = CAShapeLayer()
        let frameSize = self.frame.size
        let shapeRect = CGRect(x: 0, y: 0, width: frameSize.width, height: frameSize.height)

        shapeLayer.bounds = shapeRect
        shapeLayer.position = CGPoint(x: frameSize.width/2, y: frameSize.height/2)
        shapeLayer.fillColor = UIColor.clear.cgColor
        shapeLayer.strokeColor = color.cgColor
        shapeLayer.lineWidth = 2
        shapeLayer.lineJoin = CAShapeLayerLineJoin.round
        shapeLayer.lineDashPattern = [6,3]
        shapeLayer.path = UIBezierPath(roundedRect: shapeRect, cornerRadius: 5).cgPath

        self.layer.addSublayer(shapeLayer)
        }
}
