package esa.mo.nmf.cmt.services.mc;

import esa.mo.mc.impl.consumer.ParameterConsumerServiceImpl;
import esa.mo.nmf.cmt.ConstellationManagementTool;
import esa.mo.nmf.groundmoadapter.GroundMOAdapterImpl;
import java.util.logging.Level;
import java.util.logging.Logger;
import org.ccsds.moims.mo.mal.MALException;
import org.ccsds.moims.mo.mal.MALInteractionException;
import org.ccsds.moims.mo.mal.helpertools.helpers.HelperAttributes;
import org.ccsds.moims.mo.mal.structures.*;
import org.ccsds.moims.mo.mc.structures.*;
import org.ccsds.moims.mo.mc.structures.ParameterExpression;

public class ParameterGround {

    public static ParameterDefinition makeNewParameterDefinition(Identifier name, AttributeType rawType,
        String rawUnit, String description, boolean generationEnabled, float interval,
        ParameterExpression validityExpression, ParameterConversion conversion) {

        return new ParameterDefinition(
            name,
            description,
            rawType,
            rawUnit,
            generationEnabled,
            new Duration(interval),
            validityExpression,
            conversion,
            false);
    }

    public static void setValue(GroundMOAdapterImpl groundMOAdapter) {
        final ParameterConsumerServiceImpl serviceMCParameter = groundMOAdapter.getMCServices().getParameterService();
        Union attribute = (Union) HelperAttributes.javaType2Attribute("thisIsSomeAttribute");

        ParameterRawValue rawValue = new ParameterRawValue(4l, attribute);
        ParameterRawValueList rawValueList = new ParameterRawValueList();
        rawValueList.add(rawValue);

        try {
            serviceMCParameter.getParameterStub().setValue(rawValueList);
        } catch (MALInteractionException | MALException ex) {
            Logger.getLogger(ConstellationManagementTool.class.getName()).log(Level.SEVERE, null, ex);
        }
    }

    public static void addParameter(GroundMOAdapterImpl groundMOAdapter, ParameterRawValue value) {

        final ParameterConsumerServiceImpl serviceMCParameter = groundMOAdapter.getMCServices().getParameterService();
        String rawUnit = "GPS position CSV";
        String description = "GeoFence data for testApp";
        boolean generationEnabled = false;
        float interval = 10f;
        ParameterExpression parameterExpression = null;
        ParameterConversion parameterConversion = null;

        ParameterDefinition parDef;
        parDef = makeNewParameterDefinition(
                new Identifier("GeoFence.testApp"),
                AttributeType.STRING,
                rawUnit,
                description,
                generationEnabled,
                interval,
                parameterExpression,
                parameterConversion);

        ParameterDefinitionList requestList = new ParameterDefinitionList();
        requestList.add(parDef);

        /*
        try {
            serviceMCParameter.getParameterStub().addParameter(requestList);
            setValue(groundMOAdapter);
        } catch (MALInteractionException | MALException ex) {
            Logger.getLogger(ConstellationManagementTool.class.getName()).log(Level.SEVERE, null, ex);
        }
        */
    }
}
