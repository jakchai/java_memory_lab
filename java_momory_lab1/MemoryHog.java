import java.util.Scanner;

public class MemoryHog {
    public static void main(String[] args) {
        Scanner scanner = new Scanner(System.in);
        byte[] memoryHolder = null;

        while (true) {
            System.out.println("\n=== DevArch Java Memory Lab ===");
            //System.out.println("Current PID: " + ProcessHandle.current().pid());
            System.out.println("Current PID: " + java.lang.management.ManagementFactory.getRuntimeMXBean().getName().split("@")[0]);
            System.out.print("Enter Target RAM to occupy (MB) [or 0 to exit]: ");
            
            int targetMB = scanner.nextInt();
            if (targetMB == 0){
                scanner.close();
                break;
            }
                

            // 1. เคลียร์ของเก่าทิ้งก่อน (ถ้ามี)
            memoryHolder = null; 
            
            // 2. สั่ง System.gc() เพื่อกวาดขยะทันที
            System.out.println("Cleaning up previous heap...");
            System.gc(); 
            
            try {
                // 3. เริ่มจองใหม่
                System.out.println("Allocating " + targetMB + " MB to Java Heap...");
                memoryHolder = new byte[targetMB * 1024 * 1024];
                System.out.println("Success! Memory is now locked.");
            } catch (OutOfMemoryError e) {
                System.err.println("Error: Not enough space! Try lower value.");
                // ถ้าพลาด ให้สั่ง GC อีกรอบเพื่อคืนพื้นที่ที่อาจจะค้างอยู่
                System.gc();
                scanner.close();
            }

            System.out.println("Press Enter to continue to next cycle...");
            scanner.nextLine(); // Clear buffer
            scanner.nextLine(); // Wait for enter
            scanner.close();
        }
        scanner.close();
    }
}