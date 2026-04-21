import Foundation
import AppsFlyerLib

@MainActor
final class PenguDailyStore {
    private let storage: StorageService
    private let validation: ValidationService
    private let network: NetworkService
    private let notification: NotificationService
    
    private(set) var state: MainApplicationState = .initial
    
    init(
        storage: StorageService,
        validation: ValidationService,
        network: NetworkService,
        notification: NotificationService
    ) {
        self.storage = storage
        self.validation = validation
        self.network = network
        self.notification = notification
    }
    
    func process(_ intent: AppIntent) async -> ViewState {
        switch intent {
        case .initialize:
            return await handleInitialize()
            
        case .trackingReceived(let data):
            return await handleTracking(data)
            
        case .navigationReceived(let data):
            await handleNavigation(data)
            return .loading
            
        case .validateData:
            return await handleValidation()
            
        case .executeBusinessLogic:
            return await handleBusinessLogic()
            
        case .requestPermission:
            return await handleRequestPermission()
            
        case .deferPermission:
            return await handleDeferPermission()
            
        case .timeout:
            return .navigateToMain
            
        case .networkStatusChanged(let isConnected):
            return isConnected ? .loading : .showOfflineView
        }
    }
    
    // MARK: - Private Handlers
    
    private func handleInitialize() async -> ViewState {
        let stored = storage.loadState()
        state.tracking = stored.tracking
        state.navigation = stored.navigation
        state.mode = stored.mode
        state.isFirstLaunch = stored.isFirstLaunch
        state.permission = MainApplicationState.PermissionState(
            isGranted: stored.permission.isGranted,
            isDenied: stored.permission.isDenied,
            lastAsked: stored.permission.lastAsked
        )
        
        return .loading
    }
    
    private func handleTracking(_ data: [String: Any]) async -> ViewState {
        let converted = data.mapValues { "\($0)" }
        state.tracking = converted
        storage.saveTracking(converted)
        
        return await handleValidation()
    }
    
    private func handleNavigation(_ data: [String: Any]) {
        let converted = data.mapValues { "\($0)" }
        state.navigation = converted
        storage.saveNavigation(converted)
    }
    
    private func handleValidation() async -> ViewState {
        guard state.hasTracking() else {
            return .navigateToMain
        }
        
        do {
            if !passedV {
                let isValid = try await validation.validate()
                passedV = true
                if isValid {
                    return await handleBusinessLogic()
                } else {
                    return .navigateToMain
                }
            } else {
                return .loading
            }
        } catch {
            return .navigateToMain
        }
    }
    
    var passedV = false
    
    private func handleBusinessLogic() async -> ViewState {
        guard !state.isLocked, state.hasTracking() else {
            return .navigateToMain
        }
        
        do {
            if let temp = UserDefaults.standard.string(forKey: "temp_url"), !temp.isEmpty {
                state.endpoint = temp
                state.mode = "Active"
                state.isFirstLaunch = false
                state.isLocked = true
                storage.saveEndpoint(temp)
                storage.saveMode("Active")
                storage.markLaunched()
                
                return state.permission.canAsk ? .showPermissionPrompt : .navigateToWeb
            }
            
            // Check organic + first launch
            let attributionProcessed = state.metadata["attribution_processed"] == "true"
            if state.isOrganic() && state.isFirstLaunch && !attributionProcessed {
                state.metadata["attribution_processed"] = "true"
                try await executeOrganicFlow()
            }
            
            // Fetch endpoint
            let url = try await fetchEndpoint()
            let shouldAskPermission = state.permission.canAsk
            state.endpoint = url
            state.mode = "Active"
            state.isFirstLaunch = false
            state.isLocked = true
            
            storage.saveEndpoint(url)
            storage.saveMode("Active")
            storage.markLaunched()
            
            return shouldAskPermission ? .showPermissionPrompt : .navigateToWeb
        } catch {
            return .navigateToMain
        }
    }
    
    private func executeOrganicFlow() async throws {
        try? await Task.sleep(nanoseconds: 5_000_000_000)
        
        guard !state.isLocked else { return }
        
        let deviceID = AppsFlyerLib.shared().getAppsFlyerUID()
        var fetched = try await network.fetchAttribution(deviceID: deviceID)
        
        for (key, value) in state.navigation {
            if fetched[key] == nil {
                fetched[key] = value
            }
        }
        
        let converted = fetched.mapValues { "\($0)" }
        state.tracking = converted
        storage.saveTracking(converted)
    }
    
    private func fetchEndpoint() async throws -> String {
        guard !state.isLocked else {
            throw MVIError.notFound
        }
        
        let trackingDict = state.tracking.mapValues { $0 as Any }
        return try await network.fetchEndpoint(tracking: trackingDict)
    }
    
    private func handleRequestPermission() async -> ViewState {
        var localPermission = state.permission
        
        let updatedPermission = await withCheckedContinuation {
            (continuation: CheckedContinuation<MainApplicationState.PermissionState, Never>) in
            
            notification.requestPermission { granted in
                var permission = localPermission
                
                if granted {
                    permission.isGranted = true
                    permission.isDenied = false
                    permission.lastAsked = Date()
                    self.notification.registerForPush()
                } else {
                    permission.isGranted = false
                    permission.isDenied = true
                    permission.lastAsked = Date()
                }
                
                continuation.resume(returning: permission)
            }
        }
        
        state.permission = updatedPermission
        storage.savePermissions(updatedPermission)
        
        return .navigateToWeb
    }
    
    private func handleDeferPermission() async -> ViewState {
        state.permission.lastAsked = Date()
        storage.savePermissions(state.permission)
        return .navigateToWeb
    }
}
