// MemoryCleaner.java
public class MemoryCleaner {
    public static void main(String[] args) {
        System.out.println("=== DevArch Manual GC Trigger ===");
        System.out.println("Forcing system-wide Garbage Collection...");
        
        // สั่งประหาร Object ที่ตกค้างทันที
        System.gc(); 
        
        System.out.println("Garbage Collection requested successfully.");
        System.out.println("Check JConsole or Task Manager for results.");
    }
}