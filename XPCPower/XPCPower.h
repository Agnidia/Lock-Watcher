//
//  XPCPower.h
//  XPCPower
//
//  Created by Vitalii Parovishnyk on 06.01.2021.
//

#import <Foundation/Foundation.h>
#import "XPCPower-Swift.h"

/// The exported object of the service; one instance per connection.
@interface XPCPower : NSObject <XPCPowerProtocol>

@end
