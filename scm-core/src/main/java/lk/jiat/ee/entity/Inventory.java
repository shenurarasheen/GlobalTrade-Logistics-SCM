package lk.jiat.ee.entity;

import jakarta.persistence.*;
import lombok.Getter;
import lombok.NoArgsConstructor;
import lombok.Setter;

@Entity
@Table(name = "inventory")
@Getter
@Setter
@NoArgsConstructor
@NamedQueries({
        @NamedQuery(name = "Inventory.findAll", query = "SELECT i FROM Inventory i"),
        @NamedQuery(name = "Inventory.findInventoryBySku", query = "SELECT i FROM Inventory i WHERE i.itemSku=:sku"),
        @NamedQuery(name = "Inventory.findByLocation", query = "SELECT i FROM Inventory i WHERE i.warehouseLocation=:location"),
        @NamedQuery(name = "Inventory.findLowerThanThreshold", query = "SELECT i FROM Inventory i WHERE i.quantityOnHand <= i.reorderThreshold")
})
public class Inventory {
    @Id
    @GeneratedValue(strategy = GenerationType.IDENTITY)
    private int id;
    @Column(name = "item_sku")
    private String itemSku;
    @Column(name = "item_name", unique = true)
    private String itemName;
    @Column(name = "quantity_on_hand")
    private int quantityOnHand;
    @Column(name = "reorder_threshold")
    private int reorderThreshold;
    @Column(name = "warehouse_location")
    private String warehouseLocation;

    public Inventory(String itemSku, String itemName, int quantityOnHand, int reorderThreshold, String warehouseLocation) {
        this.itemSku = itemSku;
        this.itemName = itemName;
        this.quantityOnHand = quantityOnHand;
        this.reorderThreshold = reorderThreshold;
        this.warehouseLocation = warehouseLocation;
    }
}
