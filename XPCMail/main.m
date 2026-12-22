//
//  main.m
//  XPCMail
//
//  Created by Vitalii Parovishnyk on 09.01.2021.
//

#import <Foundation/Foundation.h>
#import "XPCMail.h"

@interface ServiceDelegate : NSObject <NSXPCListenerDelegate>
@end

@implementation ServiceDelegate

- (BOOL)listener:(NSXPCListener *)listener shouldAcceptNewConnection:(NSXPCConnection *)newConnection {
    newConnection.exportedInterface = [NSXPCInterface interfaceWithProtocol:@protocol(XPCMailProtocol)];
    
    XPCMail *exportedObject = [XPCMail new];
    newConnection.exportedObject = exportedObject;
    
    [newConnection resume];
    
    return YES;
}

@end

int main(int argc, const char *argv[])
{
    ServiceDelegate *delegate = [ServiceDelegate new];
    
    NSXPCListener *listener = [NSXPCListener serviceListener];
    listener.delegate = delegate;
    
    // Does not return.
    [listener resume];
    
    return 0;
}
