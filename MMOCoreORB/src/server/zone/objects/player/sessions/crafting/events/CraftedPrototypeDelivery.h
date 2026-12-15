#ifndef GHOSTS_CRAFTED_PROTOTYPE_DELIVERY_H
#define GHOSTS_CRAFTED_PROTOTYPE_DELIVERY_H

namespace ghosts { namespace crafting {

// The receiving inventory must have room before attempting a transfer.
// Both the delayed craft and manual hopper collection go through this gate.
// The caller retains the tool's finished state if delivery fails.
template <typename Inventory, typename Transfer>
bool tryDeliverPrototype(Inventory* inventory, Transfer transfer) {
    if (inventory == nullptr)
        return false;
    const int limit = inventory->getContainerVolumeLimit();
    const int count = inventory->getCountableObjectsRecursive();
    if (count >= limit)
        return false;
    return transfer();
}

}}
#endif
