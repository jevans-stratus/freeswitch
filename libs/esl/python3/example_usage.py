#!/usr/bin/env python3
"""
Example usage of the FreeSWITCH ESL library built with Python 3.12
"""

import ESL
import time

def main():
    # Connect to FreeSWITCH
    print("Connecting to FreeSWITCH...")
    con = ESL.ESLconnection("127.0.0.1", "8021", "ClueCon")
    
    if con.connected():
        print("✅ Connected to FreeSWITCH successfully!")
        
        # Get system status
        print("\n🔍 Getting FreeSWITCH status...")
        e = con.api("status")
        if e:
            print("Status response:")
            print(e.getBody())
        
        # Subscribe to events
        print("\n📡 Subscribing to events...")
        con.events("plain", "CHANNEL_CREATE CHANNEL_DESTROY")
        
        # Listen for events (for 10 seconds)
        print("Listening for events for 10 seconds...")
        start_time = time.time()
        
        while time.time() - start_time < 10:
            e = con.recvEventTimed(1000)  # 1 second timeout
            if e:
                event_name = e.getType()
                if event_name:
                    print(f"📨 Event received: {event_name}")
                    
                    # Get some event details
                    uuid = e.getHeader("unique-id")
                    if uuid:
                        print(f"   Call UUID: {uuid}")
        
        print("\n👋 Disconnecting...")
        con.disconnect()
        
    else:
        print("❌ Failed to connect to FreeSWITCH")
        print("Make sure FreeSWITCH is running and ESL is enabled")

if __name__ == "__main__":
    main()