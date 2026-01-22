//
//  MusicTools.swift
//  FileEditor
//
//  Created by Ran Jun on 2022/10/4.
//

import Foundation
import UIKit
import AVFoundation

class MusicTools: NSObject, AVAudioPlayerDelegate {
    
    var cacheData: [String: Data] = [:]
    var cacheMusic: [String: AudioPlayer] = [:]
    var cachePlayer: [AudioPlayer] = []
    
    private func getPlayerData(src: String) -> Data? {
        return self.cacheData[src]
    }
    private func savePlayerData(src: String, data: Data) {
        self.cacheData[src] = data
    }
    
    private func getPlayer(src: String) -> AudioPlayer? {
        return self.cacheMusic[src]
    }
    private func savePlayer(src: String, sound: AudioPlayer) {
        self.cacheMusic[src] = sound
    }
   
    
    func removeCache(src: String) {
        self.cacheData.removeValue(forKey: src)
        self.cacheMusic.removeValue(forKey: src)
    }
    func removeCache(srcs: [String]) {
        srcs.forEach { src in
            self.cacheData.removeValue(forKey: src)
            self.cacheMusic.removeValue(forKey: src)
        }
    }
    func removeCache() {
        self.cacheData.removeAll()
        self.cacheMusic.removeAll()
    }
    
    func preload(src: String) {
        let url = URL(fileURLWithPath: src)
        guard let soundData = try? Data(contentsOf: url) else {return}
        self.savePlayerData(src: src, data: soundData)
    }
    func preload(srcs: [String]) {
        srcs.forEach { src in
            self.preload(src: src)
        }
    }
    func preload(dir: String) {
        
        
    }
    deinit {
        self.removeCache()
    }
}

// MARK: - 对其他的控制(音量/时间/代理设置)
extension MusicTools {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if let soundPlayer = player as? AudioPlayer {
            if soundPlayer.loop == true {
                soundPlayer.currentTime = 0
                soundPlayer.play()
            } else {
                DispatchQueue.main.async {
                    guard let idx = self.cachePlayer.firstIndex(of: soundPlayer) else { return }
                    self.cachePlayer.remove(at: idx)
                }
            }
        }
    }
    
    func play(src: String, loop: Bool=false) {
        if loop==true,
           let player = self.cacheMusic[src] {
            player.play()
            return
        }
        
        DispatchQueue.global().async {
            var data: Data
            if let soundData = self.getPlayerData(src: src) {
                data = soundData
            } else {
                let url = URL(fileURLWithPath: src)
                guard let soundData = try? Data(contentsOf: url) else {return}
                data = soundData
            }
            
           
            try? AVAudioSession.sharedInstance().setCategory(.ambient, mode: .default)
            try? AVAudioSession.sharedInstance().setActive(true)
                           
            guard let player = try? AudioPlayer(data: data) else { return }
            player.src = src
            player.loop = loop
            player.delegate = self
            player.prepareToPlay()
            self.savePlayerData(src: src, data: data)
            if loop == true {
                self.savePlayer(src: src, sound: player)
            } else {
                self.cachePlayer.append(player)
            }
            
            player.play()
        }
    }
    
    func pause(src: String) {
        if let player = self.getPlayer(src: src) {
            player.pause()
        }
    }
       
    func stop(src: String){
        if let player = self.getPlayer(src: src) {
            player.stop()
            player.currentTime = 0
        }
    }
    func changeVolume(src: String, volume : Float){
        if let player = self.getPlayer(src: src) {
            player.volume = volume
        }
    }
    
    func setCurrentTime(src: String, currentTime : TimeInterval) {
        if let player = self.getPlayer(src: src) {
            player.currentTime = currentTime
        }
    }
    
    func getCurrentTime(src: String) -> TimeInterval {
        if let player = self.getPlayer(src: src) {
            return player.currentTime
        }
        return 0
    }
    
    func getDuration(src: String) -> TimeInterval{
        if let player = self.getPlayer(src: src) {
            return player.duration
        }
        return 0
    }
}
