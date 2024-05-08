//
//  File.swift
//  FIT3178-Project-PT-Fit
//
//  Created by Leon Ma on 8/5/2024.
//

import Foundation

protocol AddTrainerDelegate: AnyObject {
    func addTrainer(_ newTrainer: Trainer) -> Bool
}

