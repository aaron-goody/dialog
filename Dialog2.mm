//
//  Dialog2.mm
//  Dialog2
//
//  Created by Ciaran Walsh on 19/11/2007.
//

#import "Dialog2.h"
#import "TMDCommand.h"
#import "CLIProxy.h"
#import <ipc/ipc.h>

@protocol TMPlugInController
- (CGFloat)version;
@end

@interface Dialog2 : NSObject
- (id)initWithPlugInController:(id <TMPlugInController>)aController;
@end


@implementation Dialog2
{
	std::unique_ptr<ipc::server_t> _server;
}

- (id)initWithPlugInController:(id <TMPlugInController>)aController
{
	NSApp = NSApplication.sharedApplication;
	if(self = [self init])
	{
		__weak Dialog2* weakSelf = self;
		_server = std::make_unique<ipc::server_t>(DialogServerSocketName(getpid()), [weakSelf](ipc::connection_ptr client, id request){
			if([request isKindOfClass:[NSDictionary class]])
			{
				client->reply(@{ }); // The client opens the named pipes once it has this
				[weakSelf performSelector:@selector(dispatch:) withObject:request afterDelay:0];
			}
			client->close();
		});

		if(_server->path().empty())
			NSLog(@"couldn't setup dialog server."), NSBeep();
		else if(NSString* path = [[NSBundle bundleForClass:[self class]] pathForResource:@"tm_dialog2" ofType:nil])
		{
			char* oldDialog = getenv("DIALOG");
			if(oldDialog == NULL || ![@(oldDialog) isEqualToString:path])
			{
				if(oldDialog)
					setenv("DIALOG_1", oldDialog, 1);
				setenv("DIALOG", [path UTF8String], 1);
			}

			setenv("DIALOG_PORT_NAME", _server->path().c_str(), 1);
		}
	}

	return self;
}

- (void)dispatch:(id)options
{
	CLIProxy* interface = [CLIProxy proxyWithOptions:options];

	NSString* command = [interface numberOfArguments] <= 1 ? @"help" : [interface argumentAtIndex:1];

	if(id target = [TMDCommand objectForCommand:command])
			[target performSelector:@selector(handleCommand:) withObject:interface];
	else	[interface writeStringToError:@"unknown command, try help.\n"];
}

@end
/*
echo '{ menuItems = ({title = 'foo';});}' | "$DIALOG" menu
*/
