//
//  main.m
//  XPCPower
//
//  Created by Vitalii Parovishnyk on 06.01.2021.
//

#import <Foundation/Foundation.h>
#import "XPCPower.h"

/// Accepts every connection and exports a new ``XPCPower`` for it.
/// Trust boundary: the peer is not checked. Reach is limited only by this being a service bundled in the app.
@interface ServiceDelegate : NSObject <NSXPCListenerDelegate>
@end

@implementation ServiceDelegate

- (BOOL)listener:(NSXPCListener *)listener shouldAcceptNewConnection:(NSXPCConnection *)newConnection {
    newConnection.exportedInterface = [NSXPCInterface interfaceWithProtocol:@protocol(XPCPowerProtocol)];
    
    XPCPower *exportedObject = [XPCPower new];
    newConnection.exportedObject = exportedObject;
    
    [newConnection resume];
    
    return YES;
}

@end

int main(int argc, const char *argv[]) {
    ServiceDelegate *delegate = [ServiceDelegate new];
    
    NSXPCListener *listener = [NSXPCListener serviceListener];
    listener.delegate = delegate;
    
    // Does not return.
    [listener resume];
    return 0;
}
