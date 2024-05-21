//
//  DatabaseProtocol.swift
//  FIT3178-W03-Lab
//
//  Created by Leon Ma on 25/3/2024.
//

import Foundation

enum DatabaseChange {
    case add
    case remove
    case update
}

enum ListenerType {
    case trainerTeam
    case trainers
    case all
}

protocol DatabaseListener: AnyObject {
    var listenerType: ListenerType { get set }
    func onTrainerListChange(change: DatabaseChange, trainers: [Trainer])
    func onTeamChange(change: DatabaseChange, team: [TrainerTeam])
}

protocol DatabaseProtocol: AnyObject {
    func cleanup()
    
    func addListener(listener: DatabaseListener)
    func removeListener(listener: DatabaseListener)
    
    func addTrainer(name: String, age: Int, cost: Int, information: String, preferredArrangement: Int) -> Trainer
    func deleteTrainer(trainer: Trainer)
    
    func fetchAllTrainers(completion: @escaping ([Trainer]) -> Void)
}


