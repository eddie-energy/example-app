package energy.eddie.exampleapp.service;

import energy.eddie.cim.v0_82.ap.MessageDocumentHeaderMetaInformationComplexType;
import energy.eddie.exampleapp.model.db.PermissionType;
import lombok.AllArgsConstructor;
import org.springframework.stereotype.Service;

@Service
@AllArgsConstructor
public class DataNeedsService {
    public PermissionType getPermissionTypeByDataNeedId(MessageDocumentHeaderMetaInformationComplexType metaInformation) {
        var connector = metaInformation.getMessageDocumentHeaderRegion().getConnector();
        if (connector.toLowerCase().equals("aiida")) {
            return PermissionType.REAL_TIME_DATA;
        } 
        return PermissionType.VALIDATED_HISTORICAL_DATA;
    }
}
